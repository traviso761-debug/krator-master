extends RefCounted
## ZONE 2: THE BURNED RUN — DELVE #6 (DRUMS 4.0 & 4.1 DIRECTLY BENEATH T3, 2026-12-30).
## Shares T3's exact shell centre frame so the Devisers' Cellar breach (0, -5.90, +25.0) meets
## the Burned Run's swept plank bridge with 0.000 m error at any runtime design_k!
##
## Architectural & Gameplay Beats:
##   UPPER BURNED DRUM 4.0 (y = -19.79 .. -3.18 m, r = 24.9 m):
##     - Swept timber plank bridge over 14 m open burned well (z = +25.0 -> +3.0, y = -5.90 m)
##     - Intact 6-floor white Ancient stack (r = 3.0 m) that DID NOT BURN:
##         spotless top floor with 1 wooden table, 1 washed inverted celadon cup, round vessel ring, barred neck stair
##     - Internal winding spiral stair (k.helix, y = -5.90 -> -19.79 m) down to scorched ash floor
##     - Ash floor ringed with collapsed blackened galleries, 42 pairs of burnt iron door hinges, burst bean jar
##     - Fire-breached floor hole at (0, -19.79, +7.2) with knotted hauling rope down into Lower Burned Drum 4.1
##
##   LOWER BURNED DRUM 4.1 (y = -38.47 .. -21.87 m, r = 24.9 m):
##     - Rope landing Hearth of the Fire (r <= 8.2 m, solid pier) + Chalk Rhyme Mark I
##     - THE CHARRED CRUST SPAN (x = -2.2..+2.2, z = +8.5..+17.8): REAL 95 kg weight-breaking floor crust!
##         Light walk in (~82 kg) holds cleanly; loaded return with Gihon silver/bullion (>95 kg) SNAPS IT
##         and drops you 4 m into the ash pit (with timber climb-out ladder so never softlocked!)
##     - THE STALE GALLERY (NW arc, wedges 9..13): REAL bad-air pocket + Chalk Rhyme Mark II
##         Oil lantern flame visibly dims low 3 m before choking; Devisers' felt mask lets you cross clean!
##     - THE GIHON REFUGE VAULT (N/NE arc, wedges 14..18): Deepest chamber under ONE surviving glowing Ancient light strip!
##         Holds the heavy Gihon Hoard (42 kg bullion box, 14.5 kg silver ewer, 22 kg bronze standard, 12 kg frosted cold-cell)
##     - THE STONE RIB RETURN (SE arc, wedges 19..26): Intact 240 kg concrete rib — barred from outside, unlatched from inside!

const Kit := preload("res://sanctum/sn_kit.gd")
const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const J := preload("res://strongbow/inside/sbi_joiner.gd")

const KEYS := ["brz", "wood", "iron", "parch"]

const NOTES := [
	{
		"id": "brn.cup", "kind": "look", "name": "The Inverted Cup",
		"p": Vector3(1.55, -5.05, 0.85), "reach": 2.8, "say": "Examine the inverted cup on the table",
		"title": "Washed Clean and Set Upside Down",
		"body": "One thin celadon tea cup, washed and inverted on clean boards so no dust can settle inside it. Every gallery outside this white column burned down to iron hinges eight hundred years ago; in here the paint has not even blistered.",
	},
	{
		"id": "brn.ring", "kind": "look", "name": "The Round Ring on the Floor",
		"p": Vector3(-1.05, -5.82, 1.45), "reach": 2.8, "say": "Look at the faint ring on the white floor",
		"title": "Where Something Round Once Stood",
		"body": "A pale circular scar two metres across on the spotless Ancient floor, matching the rim of the frosted vessel upstairs in the Hall of the Device. Nobody in the Register writes down which floor it was lifted from.",
	},
	{
		"id": "brn.hinges", "kind": "look", "name": "Pairs of Burnt Iron Hinges",
		"p": Vector3(5.6, -19.65, 11.4), "reach": 3.2, "say": "Inspect the iron hinges in the ash",
		"title": "Hinges in Pairs",
		"body": "Two charred iron strap-hinges lying a door's height apart in grey ash — and twenty more pairs along the collapsed galleries around the drum. When Gihon fled back into Strongbow eight hundred years ago, they framed whole wooden tenements inside these drums, and all of them went up together.",
	},
	{
		"id": "brn.chalk1", "kind": "look", "name": "Chalk Rhyme Mark I",
		"p": Vector3(-2.35, -37.20, 8.35), "reach": 3.0, "say": "Read the single chalk stroke on the pier",
		"title": "Salvers' Rhyme — One Stroke",
		"body": "One fresh white chalk stroke with a horizontal bar under it — the Terrace Three bearers' mark for a thin floor. Cross empty-handed, one man at a time; never haul bullion back across charred joists.",
	},
	{
		"id": "brn.chalk2", "kind": "look", "name": "Chalk Rhyme Mark II",
		"p": Vector3(-4.20, -37.20, 17.60), "reach": 3.0, "say": "Read the two chalk strokes",
		"title": "Salvers' Rhyme — Two Strokes",
		"body": "Two white strokes over a bar — stale air ahead. The old bearers' rule is simple: watch your oil wick before you watch your feet; if you hired a Devisers' cold lamp, keep your felt mask tied tight.",
	},
	{
		"id": "brn.strip", "kind": "look", "name": "The Surviving Ancient Strip",
		"p": Vector3(-19.03, -35.40, -4.27), "reach": 4.2, "say": "Look at the glowing Ancient ceiling strip",
		"title": "One Light That Never Went Out",
		"body": "Every other panel in both drums is dead black glass. Here, thirty-eight metres under Terrace Three, one pale ribbon still hums with cool sea-green light over the crates Gihon's people stacked when they ran for the cliff.",
	},
]

## Real weighted salvage lying in the Burned Run!
## Taking the Gihon Hoard adds 14.5 + 42.0 + 22.0 + 12.0 = 90.5 kg to the player's pack (total > 160 kg!),
## which GUARANTEES breaking the 95 kg Charred Crust Span if the player walks back the way they came!
const LIES := [
	["glaze_cup", 1.68, -5.14, 0.82, 35.0, "the washed inverted celadon cup on the table"],
	["silver_ewer", -19.15, -37.67, -4.85, 22.0, "a heavy Gihon silver ewer (14.5 kg)"],
	["gihon_bullion", -19.02, -37.67, -4.18, 85.0, "a sealed Gihon bullion box (42 kg — breaks charred floors!)"],
	["bronze_standard", -18.88, -37.67, -3.55, 140.0, "a cast bronze refuge standard (22 kg)"],
	["cold_cell", -20.85, -37.81, -1.25, 10.0, "a frosted Ancient cold-cell (12 kg)"],
]


static func materials(mats: Object) -> void:
	SbiMats.materials(mats)


static func _p2(r: float, deg: float) -> Vector2:
	return SbiPlan.polar(r, deg)


static func _p3(r: float, deg: float, y := 0.0) -> Vector3:
	var v := SbiPlan.polar(r, deg)
	return Vector3(v.x, y, v.y)


static func _wdeg(w: float) -> float:
	return SbiPlan.T3_WEDGE_0 + w * SbiPlan.T3_WEDGE_STEP


static func _wrad(w: float) -> float:
	return deg_to_rad(_wdeg(w))


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var y_br := SbiPlan.T3_Y_CELLAR       # -5.90 m (plank bridge & white stack top)
	var y_lid40 := SbiPlan.T3_Y_COURT     # -3.18 m (ceiling of upper burned drum 4.0)
	var y_fl40 := SbiPlan.T3_Y_40_FLOOR   # -19.79 m (ash floor of upper burned drum 4.0)
	var y_lid41 := SbiPlan.T3_Y_41_LID    # -21.87 m (ceiling of lower burned drum 4.1)
	var y_fl41 := SbiPlan.T3_Y_41_FLOOR   # -38.47 m (floor of lower burned drum 4.1)
	var r_drum := SbiPlan.T3_R_DRUM       # 24.9 m

	# Start standing on the swept plank bridge just inside the Cellar breach looking straight at the white stack!
	z.set_meta("start", [Vector3(0.0, y_br + 0.12, 23.2), 0.0])

	# ================================================================== 1. UPPER BURNED DRUM 4.0 (y = -19.79 .. -3.18)
	var drum_poly := SbiPlan.ngon(32, r_drum)
	# Scorched cylindrical drum shell (facing inward!) + ceiling lid + ash floor with fire-breached hole at (0, +7.2)
	k.prism("sb.scorch", drum_poly, y_fl40, y_fl40 + 9.5, {"top": false, "bot": false, "in": true, "smooth": true})
	k.prism("sb.anc.conc", drum_poly, y_fl40 + 9.5, y_lid40, {"top": false, "bot": false, "in": true, "smooth": true})
	k.flat("sb.scorch", drum_poly, y_lid40, false)
	# Circular wall collider around drum 4.0 (leaving clean doorway gap at z = +24.9, x in [-1.2, +1.2], y in [-5.9, -3.5])
	for si in 32:
		var a0 := TAU * float(si) / 32.0
		var a1 := TAU * float(si + 1) / 32.0
		var am := (a0 + a1) * 0.5
		if absf(sin(am) - 1.0) < 0.04 and absf(cos(am)) < 0.12:
			# Split collider below the cellar doorway!
			k.sol_hull(PackedVector3Array([
				Vector3(cos(a0) * r_drum, y_fl40, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_fl40, sin(a1) * r_drum),
				Vector3(cos(a0) * r_drum, y_br - 0.1, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_br - 0.1, sin(a1) * r_drum),
				Vector3(cos(a0) * (r_drum + 0.6), y_fl40, sin(a0) * (r_drum + 0.6)), Vector3(cos(a1) * (r_drum + 0.6), y_fl40, sin(a1) * (r_drum + 0.6)),
			]))
			continue
		k.sol_hull(PackedVector3Array([
			Vector3(cos(a0) * r_drum, y_fl40, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_fl40, sin(a1) * r_drum),
			Vector3(cos(a0) * r_drum, y_lid40, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_lid40, sin(a1) * r_drum),
			Vector3(cos(a0) * (r_drum + 0.6), y_fl40, sin(a0) * (r_drum + 0.6)), Vector3(cos(a1) * (r_drum + 0.6), y_fl40, sin(a1) * (r_drum + 0.6)),
		]))

	# Upper Ash Floor (r = 3.0..24.9) — leave a circular breach hole around (0, +7.2) radius 2.0 m!
	# Built as clean sectors + a square deck around the hole so collider has a true open shaft
	k.arc("sb.f.ash", Vector2.ZERO, 3.0, r_drum, deg_to_rad(115.0), deg_to_rad(425.0), y_fl40, 0.50, 26, {"under": "sb.scorch"})
	k.arc("sb.f.ash", Vector2.ZERO, 9.6, r_drum, deg_to_rad(65.0), deg_to_rad(115.0), y_fl40, 0.50, 6, {"under": "sb.scorch"})
	# Narrow solid curb bridging stack door (z=+3.0) to rope hole rim (z=+5.2)
	k.sb("sb.f.ash", -2.2, y_fl40 - 0.50, 2.9, 2.2, y_fl40, 5.2, 0.0)
	k.sb("sb.f.ash", -4.6, y_fl40 - 0.50, 5.0, -2.0, y_fl40, 9.7, 0.0)
	k.sb("sb.f.ash", 2.0, y_fl40 - 0.50, 5.0, 4.6, y_fl40, 9.7, 0.0)
	# Charred collar framing the Fire-Breached Floor Hole (0, y_fl40, +7.2)
	k.push(k.at(Vector3(0.0, y_fl40, 7.2)))
	k.lathe("sb.char", PackedVector2Array([Vector2(1.85, -2.1), Vector2(1.85, 0.14), Vector2(2.15, 0.14), Vector2(2.15, -2.1)]), 16, 0.0, TAU, true)
	# Iron stake & knotted yak-hair hauling rope descending 18.7 m into Lower Burned Drum 4.1!
	k.bx("sb.iron", -0.06, 0.0, -2.25, 0.06, 0.72, -2.12, 0.008)
	k.tube("sb.rope.y", PackedVector3Array([Vector3(0.0, 0.55, -2.15), Vector3(0.0, 0.18, -1.65), Vector3(0.0, -18.65, -0.40)]), 0.028, 7)
	k.pop()

	# ---- SWEPT TIMBER PLANK BRIDGE (z = +24.80 -> +3.0, y = -5.90 m, meets Cellar threshold plate with ZERO Z-fighting!) ----
	k.sb("sb.timber", -1.25, y_br - 0.24, 3.0, 1.25, y_br, 24.80, 0.01)
	# Supporting iron girders slung beneath the plank bridge
	for sx: float in [-1.05, 1.05]:
		k.bx("sb.girder", sx - 0.08, y_br - 0.55, 3.0, sx + 0.08, y_br - 0.24, 24.6, 0.005)
	# Safety guide cable rails stopping cleanly inside the burned drum (z = 3.2..24.1 — never poking into Cellar doorway!)
	J.cable_rail(k, Vector3(-1.18, y_br, 3.2), Vector3(-1.18, y_br, 24.1), 1.02, true)
	J.cable_rail(k, Vector3(1.18, y_br, 3.2), Vector3(1.18, y_br, 24.1), 1.02, true)
	# Motivated hanging brass oil lanterns along the plank bridge (pushed clear of Cellar doorway so zero clip in 12!) + scorched beams & abyss fill!
	var br_l0 := J.lantern(k, Vector3(0.0, y_br + 2.25, 21.8), 0.48, "flame")
	var br_l1 := J.lantern(k, Vector3(0.0, y_br + 2.25, 12.6), 0.48, "flame")
	var br_l2 := J.lantern(k, Vector3(0.0, y_br + 2.25, 4.1), 0.48, "flame")
	z.call("lit", z.call("omni", br_l0, Color(1.0, 0.70, 0.36), 2.2, 18.0, {"att": 1.32}), "always")
	z.call("lit", z.call("omni", br_l1, Color(1.0, 0.66, 0.32), 2.4, 24.0, {"att": 1.28}), "always")
	z.call("lit", z.call("omni", br_l2, Color(1.0, 0.72, 0.38), 2.0, 18.0, {"att": 1.32}), "always")
	# Charred cross-cleats & uneven patched planks along bridge edges + scorched abyss trusses visible around the well!
	for pti in 5:
		var ptz := 5.5 + float(pti) * 3.8
		k.bx("sb.char", -1.24, y_br, ptz - 0.14, 1.24, y_br + 0.024, ptz + 0.14, 0.004)
	for bz: float in [8.0, 14.0, 19.5]:
		for bsx: float in [-1.0, 1.0]:
			k.bx("sb.char", bsx * 4.2, y_br - 0.35, bz - 0.18, bsx * 24.5, y_br + 0.05, bz + 0.18, 0.012)
			k.bx("sb.girder", bsx * 6.5, y_br - 3.4, bz - 0.16, bsx * 24.5, y_br - 3.0, bz + 0.16, 0.01)
			k.bx("sb.scorch", bsx * 11.0, y_br + 1.8, bz - 1.2, bsx * 24.5, y_br + 2.3, bz + 1.2, 0.02)

	# ---- THE INTACT 6-FLOOR WHITE ANCIENT STACK (r = 3.05 m, DID NOT BURN!) ----
	# Built as ONE smooth continuous 24-segment curved cylinder (`104..436 deg`) + ONE flat front doorway chord (`76..104 deg`) -> ZERO vertical facet Z-fighting!
	var st_r := 3.08
	var st_ri := 2.84
	var st_n := 24
	var a_start := deg_to_rad(104.0)
	var a_end := deg_to_rad(436.0)
	var r_out0 := PackedVector3Array()
	var r_out1 := PackedVector3Array()
	var r_in0 := PackedVector3Array()
	var r_in1 := PackedVector3Array()
	for si in st_n + 1:
		var a := lerpf(a_start, a_end, float(si) / float(st_n))
		r_out0.append(Vector3(cos(a) * st_r, y_fl40, sin(a) * st_r))
		r_out1.append(Vector3(cos(a) * st_r, y_lid40, sin(a) * st_r))
		r_in0.append(Vector3(cos(a) * st_ri, y_fl40, sin(a) * st_ri))
		r_in1.append(Vector3(cos(a) * st_ri, y_lid40, sin(a) * st_ri))
	k.sheet("sb.anc", [r_out0, r_out1], false, 1.0)
	k.sheet("sb.anc", [r_in0, r_in1], false, -1.0)
	# Colliders along the curved wall
	for si in 12:
		var a0 := lerpf(a_start, a_end, float(si) / 12.0)
		var a1 := lerpf(a_start, a_end, float(si + 1) / 12.0)
		k.sol_hull(PackedVector3Array([
			Vector3(cos(a0) * st_ri, y_fl40, sin(a0) * st_ri), Vector3(cos(a1) * st_ri, y_fl40, sin(a1) * st_ri),
			Vector3(cos(a0) * st_r, y_fl40, sin(a0) * st_r), Vector3(cos(a1) * st_r, y_fl40, sin(a1) * st_r),
			Vector3(cos(a0) * st_ri, y_lid40, sin(a0) * st_ri), Vector3(cos(a1) * st_ri, y_lid40, sin(a1) * st_ri),
			Vector3(cos(a0) * st_r, y_lid40, sin(a0) * st_r), Vector3(cos(a1) * st_r, y_lid40, sin(a1) * st_r),
		]))
	# Single clean front doorway chord (`76..104 deg`) with top & bottom portals!
	var dp0 := Vector2(cos(deg_to_rad(76.0)) * st_r, sin(deg_to_rad(76.0)) * st_r)
	var dp1 := Vector2(cos(deg_to_rad(104.0)) * st_r, sin(deg_to_rad(104.0)) * st_r)
	var dp_l := dp0.distance_to(dp1)
	k.wall("sb.anc", dp0, dp1, 0.24, y_fl40, y_lid40, [
		{"s": dp_l * 0.5, "w": 1.20, "h": 2.35, "y": y_br, "head": "flat"},
		{"s": dp_l * 0.5, "w": 1.20, "h": 2.35, "y": y_fl40, "head": "flat"},
	], {"at": Vector2.ZERO, "back": true, "backkey": "sb.anc", "revkey": "sb.anc.dark"})
	# Flush recessed Ancient ceiling light medallion inside the spotless white stack top (motivates stack_l!)
	k.push(k.at(Vector3(0.0, y_lid40 - 0.04, 1.15)))
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.42, 0.04), Vector2(0.0, 0.04)]), 16)
	k.lathe("sb.opal", PackedVector2Array([Vector2(0.0, -0.02), Vector2(0.32, -0.02), Vector2(0.32, 0.0), Vector2(0.0, 0.0)]), 16)
	k.pop()

	# Spotless top floor inside white stack (y = -5.90 m, opening for spiral stair on the east half!)
	k.arc("sb.f.white", Vector2.ZERO, 0.0, 2.85, deg_to_rad(10.0), deg_to_rad(195.0), y_br, 0.22, 10, {"under": "sb.anc"})
	k.arc("sb.f.white", Vector2.ZERO, 0.0, 2.85, 0.0, TAU, y_fl40, 0.25, 16, {"under": "sb.anc"})
	# Clean central newel post inside white stack (r = 0.55 m) + 72-step smooth winding spiral stair (y = -19.79 -> -5.90 m!)
	k.prism("sb.anc", SbiPlan.ngon(16, 0.55), y_fl40, y_lid40, {"top": false, "smooth": true})
	k.sol_cyl(Vector3(0.0, y_fl40, 0.0), 0.58, y_lid40 - y_fl40)
	var n_steps := 72
	var s_rise := (y_br - y_fl40) / float(n_steps)
	var s_dth := deg_to_rad(15.0)
	k.helix("sb.f.white", Vector2.ZERO, 0.62, 2.72, y_fl40, deg_to_rad(205.0), s_dth, s_rise, n_steps, {"thick": 0.24, "nose": "sb.anc.dark", "per": 2})
	# Wooden table (cleanly clear of central pillar!) holding the single washed inverted celadon pickup cup + vessel scar ring!
	J.inverted_cup_table(k, Vector3(1.55, y_br, 0.85))
	k.push(k.at(Vector3(-1.05, y_br + 0.012, 1.45)))
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(0.54, 0.0), Vector2(0.60, 0.0), Vector2(0.60, 0.010), Vector2(0.54, 0.010)]), 24)
	k.pop()
	# Sleek bronze stair curb & rail around the spiral stair drop-off edge (cleanly finishes the floor edge!)
	J.cable_rail(k, Vector3(-2.65, y_br, -0.35), Vector3(-0.62, y_br, -0.10), 0.94, false)
	J.cable_rail(k, Vector3(0.62, y_br, 0.12), Vector3(2.65, y_br, 0.44), 0.94, false)
	# Recessed bolted iron bulkhead hatch leading up to the leaning neck (sealed, framed cleanly into the white wall!)
	k.push(k.at(Vector3(0.0, y_br, -2.62), 0.0))
	k.bx("sb.anc.dark", -0.86, 0.0, -0.14, 0.86, 2.24, 0.06, 0.015)
	k.bx("sb.iron", -0.70, 0.08, 0.04, 0.70, 2.12, 0.10, 0.008)
	for hbi in 3:
		k.bx("sb.brz", -0.76, 0.52 + float(hbi) * 0.58, 0.09, 0.76, 0.60 + float(hbi) * 0.58, 0.15, 0.004)
	k.pop()

	# Collapsed charred gallery stubs, mud walls & 42 PAIRS OF BURNT IRON DOOR HINGES in the upper ash!
	for gi in 12:
		var ang := deg_to_rad(float(gi) * 30.0 + 12.0)
		var rp := Vector3(cos(ang) * 19.5, y_fl40, sin(ang) * 19.5)
		# Collapsed charred gallery floor bracket & scorched stub beams at y = -13.5 m & -9.5 m
		for gy: float in [y_fl40 + 5.8, y_fl40 + 10.6]:
			k.push(k.at(Vector3(cos(ang) * 22.8, gy, sin(ang) * 22.8), -ang))
			k.bx("sb.char", -1.8, -0.18, -1.6, 1.8, 0.06, 1.6, 0.015)
			k.pop()
		# Slumped hasty refuge mud partition stub on ash floor
		if gi % 2 == 0:
			k.push(k.at(rp, -ang))
			k.bx("sb.mud", -2.2, 0.0, -0.24, 2.2, 2.15, 0.24, 0.04, "b")
			k.sol_box(-2.2, 0.0, -0.24, 2.2, 2.15, 0.24)
			k.pop()
	# 42 pairs of burnt iron hinges scattered in pairs around the ash ring!
	for hi in 42:
		var ha := deg_to_rad(float(hi) * 8.4 + 4.0)
		var hr := 6.5 + fposmod(float(hi) * 3.7, 15.8)
		var hp := Vector3(cos(ha) * hr, y_fl40 + 0.01, sin(ha) * hr)
		if hp.distance_to(Vector3(0.0, y_fl40, 7.2)) > 3.2:
			J.hinge_pair(k, hp, ha * 1.7)
	# Burst bean jar near the rope hole
	J.bean_sack(k, Vector3(3.1, y_fl40, 6.2), 0.7, 0.85)

	# Interactive Rope Descent & Ascent between Upper Drum 4.0 (-19.79) and Lower Drum 4.1 (-38.47)!
	z.call("use", Vector3(0.0, y_fl40 + 0.9, 5.4), "Climb down knotted rope into Lower Burned Drum", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("sound", "rope", z.global_transform * Vector3(0.0, y_fl40, 7.2), 1.0)
		h.call("haul_in", "burned", [
			Vector3(0.0, y_fl40 + 0.1, 6.1), Vector3(0.0, y_fl40 - 2.5, 6.8),
			Vector3(0.0, y_fl41 + 2.0, 6.8), Vector3(0.0, y_fl41 + 0.15, 5.4)
		], 2.2, {"dark": 0.45})
		return true, {"sub": "18.7 m descent into Drum 4.1", "reach": 3.0})

	z.call("use", Vector3(0.0, y_fl41 + 1.1, 6.4), "Haul up knotted rope to Upper Burned Drum", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("sound", "rope", z.global_transform * Vector3(0.0, y_fl41, 7.2), 1.0)
		h.call("haul_in", "burned", [
			Vector3(0.0, y_fl41 + 0.15, 6.6), Vector3(0.0, y_fl40 - 2.2, 6.8),
			Vector3(0.0, y_fl40 + 0.15, 5.2)
		], 2.4, {"dark": 0.45})
		return true, {"sub": "climb out with your haul", "reach": 3.2})

	# ================================================================== 2. LOWER BURNED DRUM 4.1 (y = -38.47 .. -21.87)
	# Outer drum shell & ceiling lid (outer r=24.9 wall stops cleanly at y_fl41 - 0.55 = -39.02 m, giving +0.61 m headroom above T2's ring!)
	k.prism("sb.scorch", drum_poly, y_fl41 - 0.55, y_lid41, {"top": false, "bot": false, "in": true, "smooth": true})
	k.flat("sb.scorch", drum_poly, y_lid41, false)
	for si in 32:
		var a0 := TAU * float(si) / 32.0
		var a1 := TAU * float(si + 1) / 32.0
		k.sol_hull(PackedVector3Array([
			Vector3(cos(a0) * r_drum, y_fl41 - 0.55, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_fl41 - 0.55, sin(a1) * r_drum),
			Vector3(cos(a0) * r_drum, y_lid41, sin(a0) * r_drum), Vector3(cos(a1) * r_drum, y_lid41, sin(a1) * r_drum),
			Vector3(cos(a0) * (r_drum + 0.6), y_fl41 - 0.55, sin(a0) * (r_drum + 0.6)), Vector3(cos(a1) * (r_drum + 0.6), y_fl41 - 0.55, sin(a1) * (r_drum + 0.6)),
		]))

	# 2a. Central Rope Landing Hearth (`brn.low_land`, r <= 8.6 m, solid pale Ancient concrete hub!)
	k.arc("sb.flag", Vector2.ZERO, 0.0, 8.6, 0.0, TAU, y_fl41, 0.55, 24, {"under": "sb.anc.conc"})
	# Cold hearth stones & ashes in the centre
	k.push(k.at(Vector3(0.0, y_fl41, 0.0)))
	k.lathe("sb.ash", PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.4, 0.0), Vector2(1.1, 0.22), Vector2(0.0, 0.28)]), 14)
	k.pop()

	# 2b. Deep 2.5 m Ash Pit floor beneath the Charred Crust Span (y = -40.97 m, clears T2 ceiling cleanly!) + climb-out ladder so player NEVER softlocks!
	var y_pit := y_fl41 - 2.5
	k.arc("sb.f.ash", Vector2.ZERO, 8.4, 17.8, deg_to_rad(55.0), deg_to_rad(125.0), y_pit, 0.35, 10, {"under": "sb.scorch"})
	# Climb-out wooden ladder on the Hearth face of the pit (x = 0, z = +8.75, y = y_pit -> y_fl41)
	k.push(k.at(Vector3(0.0, y_pit, 8.75), 0.0))
	for sx: float in [-0.32, 0.32]:
		k.bx("sb.timber", sx - 0.04, 0.0, -0.05, sx + 0.04, 2.65, 0.05, 0.005)
	for ri in 8:
		k.bx("sb.timber", -0.32, 0.30 * float(ri + 1), -0.03, 0.32, 0.30 * float(ri + 1) + 0.06, 0.03, 0.004)
	k.pop()
	z.call("use", Vector3(0.0, y_pit + 1.2, 9.1), "Climb ladder back to the Hearth", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("sound", "wood", z.global_transform * Vector3(0.0, y_pit, 8.75), 0.9)
		h.call("haul_in", "burned", [Vector3(0.0, y_pit + 0.2, 9.1), Vector3(0.0, y_fl41 + 0.15, 7.6)], 1.3)
		return true, {"sub": "out of the ash pit", "reach": 3.0})

	# 2c. THE CHARRED CRUST SPAN (`brn.crust_way`: x = -2.2..2.2, z = +8.5..+17.8, y = y_fl41)
	# Built as a live `mover` registered with SbiDelve: snaps & disappears when mass > 95 kg!
	var crust_k := Kit.new()
	crust_k.sb("sb.crust", -2.2, -0.22, -4.65, 2.2, 0.0, 4.65, 0.012)
	for ji in 5:
		var jx := lerpf(-1.85, 1.85, float(ji) / 4.0)
		crust_k.bx("sb.char", jx - 0.07, -0.42, -4.60, jx + 0.07, -0.22, 4.60, 0.005)
	var crust_node: Node3D = z.call("mover", "CharredCrustSpan", crust_k, Transform3D(Basis.IDENTITY, Vector3(0.0, y_fl41, 13.15)), true)
	if z.get("host") != null and z.get("host").get("delve") != null:
		z.get("host").get("delve").call("register_crust_visual", "brn_charred_span", crust_node, Vector3(0.0, y_pit + 0.15, 10.6), "burned")

	# Chalk Rhyme Mark I pier seated 100% INSIDE the solid Hearth concrete (z = 7.1..7.9 -> ZERO pit overhang!) + real resting brass delve lantern!
	k.bx("sb.anc.conc", -2.7, y_fl41, 7.1, -2.15, y_fl41 + 2.8, 7.9, 0.02, "b")
	k.sol_box(-2.7, y_fl41, 7.1, -2.15, y_fl41 + 2.8, 7.9)
	J.chalk_mark(k, Vector3(-2.14, y_fl41 + 1.35, 7.5), PI * 0.5, 1)
	var mk1_o := J.lantern(k, Vector3(-1.78, y_fl41 + 0.14, 7.55), 0.0, "flame")
	z.call("lit", z.call("omni", mk1_o + Vector3(0.0, 0.35, 0.0), Color(1.0, 0.68, 0.32), 2.2, 18.0, {"att": 1.32}), "always")

	# 2d. Outer Ring Floor of Lower Drum 4.1 (r = 15.2..24.8, wedges 7..27: landing apron + Stale Gallery + Refuge Vault + Stone Rib Return!)
	k.arc("sb.f.ash", Vector2.ZERO, 15.0, r_drum, _wrad(7.0), _wrad(14.0), y_fl41, 0.55, 16, {"under": "sb.scorch"})
	# Gihon Refuge Vault floor (wedges 14..18, clean stone flags under surviving Ancient strip!)
	k.arc("sb.flag", Vector2.ZERO, 15.0, r_drum, _wrad(14.0), _wrad(18.5), y_fl41, 0.55, 10, {"under": "sb.anc.conc"})
	# Intact Stone Rib Return floor (wedges 18.5..27.0, massive 240 kg pale concrete rib!)
	k.arc("sb.anc.conc", Vector2.ZERO, 15.0, r_drum, _wrad(18.5), _wrad(27.0), y_fl41, 0.65, 16, {"under": "sb.anc.conc"})
	# Solid concrete causeway connecting Stone Rib Return (wedge 26.5, angle ~318 deg -> x=+11.3, z=-10.0) straight to Hearth (r=8.4)!
	var ret_deg := _wdeg(25.5)
	var ret_rad := deg_to_rad(ret_deg)
	var ret_yaw := atan2(-cos(ret_rad), -sin(ret_rad))
	k.push(k.at(_p3(8.2, ret_deg, y_fl41), ret_yaw))
	k.sb("sb.anc.conc", -1.8, -0.60, -7.4, 1.8, 0.0, 0.4, 0.015)
	k.pop()

	# Inner ring walls enclosing the Stale Gallery, Refuge Vault, and Stone Rib Return (r = 15.1, h = 4.4 m)
	for wi in range(8, 27):
		if wi == 25:
			continue   # open entry from Stone Rib Return causeway to Hearth!
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		var p0 := _p2(15.2, a0)
		var p1 := _p2(15.2, a1)
		var ops: Array = []
		if wi == 8:
			# Open landing from Charred Crust Span into Stale Gallery!
			ops.append({"s": p0.distance_to(p1) * 0.5, "w": 3.2, "h": 3.6, "y": y_fl41, "head": "flat"})
		var wk := "sb.anc.conc" if wi >= 19 else "sb.mud"
		k.wall(wk, p0, p1, 0.42, y_fl41, y_fl41 + 4.4, ops, {"at": _p2(20.0, _wdeg(wi)), "back": true, "backkey": "sb.scorch"})
	# Ceiling over the outer ring galleries (smooth scorched ceiling underside — NO concrete wall tie-rod holes on ceiling!)
	k.arc("sb.scorch", Vector2.ZERO, 15.0, r_drum, _wrad(7.5), _wrad(26.5), y_fl41 + 4.45, 0.35, 32, {"under": "sb.scorch", "solid": false})

	# Chalk Rhyme Mark II at the mouth of the Stale Gallery!
	J.chalk_mark(k, Vector3(-4.2, y_fl41 + 1.40, 17.6), deg_to_rad(140.0), 2)
	# Heavy dust motes hovering in the Stale Gallery (visual bad-air atmosphere!)
	z.call("dust", Vector3(-13.2, y_fl41 + 2.0, 14.3), Vector3(11.0, 3.6, 11.0), 140, Color(0.76, 0.72, 0.64), 0.018)

	# ---- 2e. THE GIHON REFUGE VAULT (wedges 14..18) & ONE SURVIVING GLOWING ANCIENT STRIP! ----
	var vault_c := _p3(19.5, _wdeg(16.0), y_fl41)
	# Vault doorway wall from Stale Gallery (wedge 13.8)
	var vd_a := _wdeg(13.8)
	var vp0 := _p2(15.2, vd_a)
	var vp1 := _p2(24.7, vd_a)
	k.wall("sb.anc.conc", vp0, vp1, 0.48, y_fl41, y_fl41 + 4.4, [
		{"s": vp0.distance_to(vp1) * 0.5, "w": 2.2, "h": 2.8, "y": y_fl41, "head": "flat"}
	], {"at": _p2(19.5, _wdeg(16.0)), "back": true, "backkey": "sb.scorch", "revkey": "sb.iron"})

	# Surviving glowing Ancient ceiling strip framed inside a recessed metal troffer right over the Refuge Hoard!
	k.push(k.at(vault_c + Vector3(0.0, 4.18, 0.0), -_wrad(16.0)))
	k.bx("sb.anc.dark", -0.34, -0.10, -3.38, 0.34, 0.16, 3.38, 0.008)
	k.bx("sb.anc.glow", -0.22, -0.12, -3.22, 0.22, -0.04, 3.22, 0.0)
	k.pop()
	# Soft shadowless cool sea-green glow (no detached circular shadow disc under the table!)
	var strip_l: Light3D = z.call("omni", vault_c + Vector3(0.0, 3.45, 0.0), Color(0.58, 0.90, 0.96), 3.4, 15.5, {"shadow": false, "att": 1.25, "name": "SurvivingAncientStrip"})
	z.call("lit", strip_l, "always")

	# Rich Gihon Refuge Hoard: staging table, stacked iron-bound bullion strongboxes, supply crates, bean sacks & rolled banners!
	J.trestle_table(k, vault_c, -_wrad(16.0), 2.4, 1.0, 0.80, "sb.wood.d")
	J.strongbox(k, _p3(21.4, _wdeg(15.2), y_fl41), -_wrad(15.2), 1.15, 0.64, 0.66)
	J.strongbox(k, _p3(21.4, _wdeg(15.2), y_fl41 + 0.66), -_wrad(15.2) + 0.12, 0.92, 0.54, 0.52)
	J.strongbox(k, _p3(21.6, _wdeg(16.9), y_fl41), -_wrad(16.9), 1.05, 0.58, 0.60)
	J.strongbox(k, _p3(18.0, _wdeg(16.8), y_fl41), -_wrad(16.8) + 0.25, 0.95, 0.56, 0.58)
	# Stacked wooden refuge supply crates & bronze-banded amphorae / chests lining the vault walls
	for ci in 4:
		var cw := 14.7 + float(ci) * 0.85
		var cp := _p3(22.4, _wdeg(cw), y_fl41)
		k.push(k.at(cp, -_wrad(cw) + 0.15 * float(ci)))
		k.bx("sb.timber", -0.48, 0.0, -0.38, 0.48, 0.72, 0.38, 0.01, "b")
		k.bx("sb.iron", -0.50, 0.14, -0.40, 0.50, 0.20, 0.40, 0.002)
		k.bx("sb.iron", -0.50, 0.54, -0.40, 0.50, 0.60, 0.40, 0.002)
		if ci % 2 == 0:
			k.bx("sb.timber", -0.38, 0.72, -0.32, 0.38, 1.28, 0.32, 0.008, "b")
		k.sol_box(-0.50, 0.0, -0.40, 0.50, 1.28, 0.40)
		k.pop()
	J.bean_sack(k, _p3(17.4, _wdeg(15.0), y_fl41), 0.5)
	J.bean_sack(k, _p3(17.6, _wdeg(15.5), y_fl41), 1.7)
	J.bean_sack(k, _p3(17.2, _wdeg(16.2), y_fl41), 2.4)
	J.rope_coil(k, _p3(18.2, _wdeg(15.3), y_fl41), 0.8, "sb.rope.m")

	# ---- 2f. THE BARRED STONE RIB RETURN DOOR (wedge 18.6: barred from outside, unlatched from inside the Vault!) ----
	var rb_deg := _wdeg(18.6)
	var rbp0 := _p2(15.2, rb_deg)
	var rbp1 := _p2(24.7, rb_deg)
	var rb_mid := (rbp0 + rbp1) * 0.5
	var rb_yaw := atan2(-(rbp1.y - rbp0.y), rbp1.x - rbp0.x)
	k.wall("sb.anc.conc", rbp0, rbp1, 0.52, y_fl41, y_fl41 + 4.4, [
		{"s": rbp0.distance_to(rbp1) * 0.5, "w": 2.2, "h": 2.8, "y": y_fl41, "head": "flat"}
	], {"at": _p2(19.5, _wdeg(16.0)), "back": true, "backkey": "sb.anc.conc", "revkey": "sb.iron"})

	# Sliding bronze-and-iron door that opens ONLY once `burned.rib_unbarred` is unlatched from inside the Vault!
	var rib_door: Dictionary = z.call("bronze", "StoneRibDoor", Transform3D(Basis(Vector3.UP, rb_yaw), Vector3(rb_mid.x, y_fl41, rb_mid.y)), 2.15, 2.75, {
		"key": "sb.iron", "near": 3.4,
		"when": func() -> bool: return bool(z.get("host").call("has", "burned.rib_unbarred")),
	})
	# From outside (Stone Rib side): tells player it's barred from the Vault side
	z.call("tells", rib_door, -1.0, "Try the iron-barred door", "barred from the other side", "Barred From Inside",
		"A heavy refuge bolt drops into an iron keep on the far face. Whoever reaches the Refuge Vault through the Stale Gallery can lift this bar and haul a full load straight back along the concrete rib.")
	# From inside the Vault: `[E]` Unlatch Iron Bar!
	var latch_p := _p3(19.5, _wdeg(18.0), y_fl41 + 1.35)
	z.call("use", latch_p, "Lift the iron bar on the Stone Rib Return", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		if bool(h.call("has", "burned.rib_unbarred")):
			return true
		h.call("set_flag", "burned.rib_unbarred", true)
		h.call("sound", "latch", z.global_transform * latch_p, 1.0)
		h.call("toast", "Stone Rib Return Unbarred", "The heavy bolt slams clear. The intact concrete rib beyond holds 240 kg — you can carry the full Gihon hoard back to the rope without touching the charred joists.", 7.5)
		return true, {
			"sub": "heavy iron refuge bolt", "reach": 3.2,
			"until": func() -> bool: return bool(z.get("host").call("has", "burned.rib_unbarred")),
		})

	# ================================================================== 3. ATMOSPHERIC LIGHTING & BOUNCE (DARK RUIN DISCIPLINE!)
	# Subtle pale bounce inside the intact white stack top (contrast against soot outside!)
	var stack_l: Light3D = z.call("omni", Vector3(0.0, y_br + 2.15, 0.0), Color(0.88, 0.90, 0.94), 1.10, 8.5, {"att": 1.45})
	z.call("lit", stack_l, "always")
	# Very dim cool-ash shaft spill down from the fire-breached floor hole + warm-umber abyss bounce so silhouettes read clearly!
	var hearth_l: Light3D = z.call("omni", Vector3(0.0, y_fl41 + 5.2, 9.5), Color(0.84, 0.74, 0.62), 1.65, 24.0, {"att": 1.32})
	z.call("lit", hearth_l, "always")
	var ash_l: Light3D = z.call("omni", Vector3(2.5, y_fl40 + 5.0, 9.5), Color(0.82, 0.72, 0.60), 1.45, 24.0, {"att": 1.35})
	z.call("lit", ash_l, "always")

	# Two clean power-of-two VoxelGI boxes (Upper Drum 4.0 + Lower Drum 4.1)
	z.call("bounce", Vector3(0.0, (y_fl40 + y_lid40) * 0.5, 0.0), Vector3(48.0, 16.0, 48.0), {"sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 0.9})
	z.call("bounce", Vector3(0.0, (y_fl41 + y_lid41) * 0.5, 0.0), Vector3(48.0, 16.0, 48.0), {"more": true, "sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 0.9})
	z.call("probe", Vector3(0.0, y_br + 1.2, 0.0), Vector3(12.0, 5.0, 12.0), {"interior": true, "k": 0.85})
	z.call("probe", vault_c + Vector3(0.0, 2.0, 0.0), Vector3(16.0, 5.0, 16.0), {"interior": true, "k": 0.95})
