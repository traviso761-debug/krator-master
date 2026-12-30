extends RefCounted
## ZONE 1: TERRACE THREE & THE RARE DEVISERS GUILDHOUSE (2026-12-30).
## Built strictly to SHELL-AS-BUILT.md §5 (K = 0.6919444, local origin = T3 shell centre at ring floor y = 0.0):
##   - Western Deck (r = 39.7..48.2, wedges 0..17) with cable balustrade & Scrap Xanadu arcade
##   - Upper Ring Rooms (r = 27.3..39.7, wedges 0..17) + Gutted Ruin Arc (18..24) beyond the Last Lamp
##   - Hall of the Device (wedges 7–8): bronze-ribbed glass dome (9.4 m), morning 47 deg 9-mirror sunbeam,
##     un-thawing frosted Ancient vessel, frost-tide floor shader, 9 chalk rings + 10th mirror crate
##   - East Garden Cloister (r = 25.4..27.3) with cable balustrade & Monks' palm-polished pier
##   - Sunken Garden on Burned Drum 4.0 lid (y = -3.18 m): beans ONLY in bright mirror strip, ferns in shade
##   - Lower Storey flush with garden (y = -3.18 m, wedges 4..12): Store, Archive, Members' Hall (2.6 m shaft), Strongroom, Dormitory
##   - Cellar in saucer bowl (y = -5.90 m, wedges 7..9): new-coursed masonry patch, tended Cellar Lamp, door into Burned Run
##   - Exterior 9 Brink Mirrors high above SSE lip

const Kit := preload("res://sanctum/sn_kit.gd")
const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const J := preload("res://strongbow/inside/sbi_joiner.gd")

const KEYS := ["brz", "wood", "iron", "parch"]

const NOTES := [
	{
		"id": "t3.vessel", "kind": "look", "name": "The Frosted Vessel",
		"p": Vector3(-0.39, 1.35, 33.50), "reach": 4.2, "say": "Examine the frosted vessel",
		"title": "The Un-Thawing Vessel",
		"body": "Two and a half metres of seamless pale casing, flared like a bell and cold enough to numb bare knuckles at a hand's breadth. Even when all nine brink mirrors lay their morning sun straight across it, a collar of dry white rime refuses to quit the foot. The bronze floor drain beside it has never carried a drop.",
	},
	{
		"id": "t3.chalk_rings", "kind": "look", "name": "Nine Chalk Rings",
		"p": Vector3(1.85, 0.08, 32.10), "reach": 3.8, "say": "Read the chalk rings on the slabs",
		"title": "Nine Rings — and a Tenth Unmarked",
		"body": "Nine pale chalk circles drawn around the vessel by the Register clerks, one for each brink mirror's noon tide. In the dark hours the frost creeps past the sixth; at nine in the morning it draws back to the second. A tenth ring is scored faint into the travertine with no tally beside it — waiting for the crated mirror by the north pier.",
	},
	{
		"id": "t3.register_book", "kind": "read", "name": "The Licence Register",
		"p": Vector3(10.80, 1.15, 31.60), "reach": 3.0, "say": "Read the open Licence Register",
		"title": "The Register of Sealed Finds",
		"body": "Weights, seal impressions, bearers' marks, and the Sultan's Fifth entered in straight Xanadui columns. On the left leaf, fourteen names in a row are struck through with one dry ink line — every one of them marked 'Bound for Godshearth'.",
	},
	{
		"id": "t3.monks_patch", "kind": "look", "name": "The Palm-Polished Pier",
		"p": Vector3(-13.80, 1.25, 22.90), "reach": 3.0, "say": "Touch the polished patch on the stone",
		"title": "Where the History Monks Lay Their Hands",
		"body": "A pale palm-sized hollow rubbed mirror-smooth into the travertine jamb at shoulder height. Every History Monk who comes up to inspect the lower Archive pauses here a breath and presses the heel of one hand to the stone before taking the garden stair.",
	},
	{
		"id": "t3.millstone", "kind": "look", "name": "Six-Groove Millstone",
		"p": Vector3(-31.98, 0.90, 9.98), "reach": 3.2, "say": "Examine the carved millstone table",
		"title": "The Six-Groove Stone",
		"body": "A heavy grey tuff runner-stone set on a masonry drum for the lift crew's tea table. Six deep radial grooves are cut into its face — not the usual eight of a grain mill. Nobody in the tea house remembers what used to turn on it, only that the brass pot sits level between two grooves.",
	},
	{
		"id": "t3.factor_desk", "kind": "read", "name": "Factor's Ledger",
		"p": Vector3(-27.25, 1.15, 19.32), "reach": 3.0, "say": "Read the Factor's dispatch note",
		"title": "The Factor's Note on the Drums Below",
		"body": "'Two drums under our own beans, scorched clean to the ribs eight hundred years ago when Gihon ran back into the cliff. The upper planks hold to the white stack. Below the floor hole the charred joists will not carry a loaded bearer back out — whoever reaches the old vault must unbar the outer concrete rib from inside.'",
	},
	{
		"id": "t3.last_lamp", "kind": "look", "name": "The Last Lamp of Terrace Three",
		"p": Vector3(-26.84, 2.05, -15.91), "reach": 3.5, "say": "Look past the Last Lamp",
		"title": "The Last Lamp",
		"body": "A heavy brass-and-iron lantern kept trimmed and burning day and night beside the Xanadui plaque. Beyond wedge seventeen the ring runs bare concrete and dead black light strips under the outcasts' drum — no oil, no sweepers, no light except what you carry.",
	},
	{
		"id": "t3.neck_door", "kind": "look", "name": "Sealed Neck Door",
		"p": Vector3(-0.20, -1.90, 16.95), "reach": 3.4, "say": "Inspect the bolted door in the leaning neck",
		"title": "The Door Into the Leaning Neck",
		"body": "Pale seamless Ancient metal rising out of the sunken garden at a quiet slant. Its oval door is stapled shut with three iron bars driven into the concrete by the Order's masons. Above Terrace Three nobody in Xanadu keeps a room.",
	},
	{
		"id": "t3.cellar_patch", "kind": "look", "name": "New-Coursed Cellar Masonry",
		"p": Vector3(3.20, -4.60, 25.45), "reach": 3.2, "say": "Inspect the new-coursed masonry patch",
		"title": "The Breached Drum Wall",
		"body": "Fresh dressed sandstone blocks framing a low iron-bound doorway cut straight through the outer ring of Burned Drum 4.0. A trimmed cellar lantern hangs at the jamb — the last tended light before the Burned Run.",
	},
]

const LIES := [
	["bean_ration", -3.2, -2.42, 31.2, 20.0, "a sack of mirror-strip beans in the Members' Hall"],
	["rope_coil", -3.6, -5.88, 27.6, 45.0, "a spare coil of yak-hair rope beside the cellar lamp"],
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
	# Start standing on the Western Deck looking straight toward the Hall of the Device & Licence Gate!
	var start_p := _p3(43.2, _wdeg(6.2), 0.15)
	z.set_meta("start", [start_p, -15.0])

	var a_pub0 := _wrad(-0.5)
	var a_pub1 := _wrad(17.5)
	var a_gut1 := _wrad(24.5)
	var a_hall0 := _wrad(6.5)
	var a_hall1 := _wrad(8.5)
	var hall_deg := _wdeg(7.5)
	var hall_c := _p3(33.5, hall_deg, 0.0)

	# Set exact Hall vessel centre on the frost-tide floor shader!
	if SbiMats.frost_floor_mat != null:
		SbiMats.frost_floor_mat.set_shader_parameter("centre", hall_c)

	# ================================================================== 1. FLOORS & CEILINGS (UPPER RING + DECK + CLOISTER)
	# Western Deck (r = 39.7..48.2, wedges 0..17) + South Lift L2 Landing Apron at Wedge 0 (r = 47.9..53.2 so L2 meets T3 unobstructed!)
	k.arc("sb.f.trav", Vector2.ZERO, SbiPlan.T3_R_OUT, SbiPlan.T3_R_DECK - 0.15, a_pub0, a_pub1, 0.0, 0.45, 36, {"under": "sb.anc.conc", "edge": "sb.sand", "outer": true})
	k.arc("sb.flag", Vector2.ZERO, SbiPlan.T3_R_DECK - 0.35, 53.2, _wrad(-0.32), _wrad(0.32), 0.0, 0.45, 4, {"under": "sb.anc.conc", "edge": "sb.brz", "outer": true})
	J.cable_rail(k, _p3(47.95, _wdeg(-0.32), 0.0), _p3(53.10, _wdeg(-0.32), 0.0), 1.08, true)
	J.cable_rail(k, _p3(47.95, _wdeg(0.32), 0.0), _p3(53.10, _wdeg(0.32), 0.0), 1.08, true)
	# Outer Deck Coping & Taut Cable Balustrade (r = 47.9, leaving clean boarding portals at Wedge 0 for L2 lift & Wedge 17.5 for North W1 bridge!)
	for wi in range(0, 18):
		if wi == 0:
			J.cable_rail(k, _p3(47.95, _wdeg(-0.5), 0.0), _p3(47.95, _wdeg(-0.32), 0.0), 1.08, true)
			J.cable_rail(k, _p3(47.95, _wdeg(0.32), 0.0), _p3(47.95, _wdeg(0.5), 0.0), 1.08, true)
			continue
		var p0 := _p3(47.95, _wdeg(wi - 0.5), 0.0)
		var p1 := _p3(47.95, _wdeg(wi + 0.5), 0.0)
		J.cable_rail(k, p0, p1, 1.08, true)
	# Deck end safety rails (south of wedge 0, north of wedge 17 leaving 3.2 m north bridge opening r=42.8..46.0 to Wall Lift W1!)
	J.cable_rail(k, _p3(39.8, _wdeg(-0.5), 0.0), _p3(47.95, _wdeg(-0.5), 0.0), 1.08, true)
	J.cable_rail(k, _p3(39.8, _wdeg(17.5), 0.0), _p3(42.8, _wdeg(17.5), 0.0), 1.08, true)
	J.cable_rail(k, _p3(46.0, _wdeg(17.5), 0.0), _p3(47.95, _wdeg(17.5), 0.0), 1.08, true)

	# Upper Ring Floors (per room material!)
	# Wedges 0..2: South Way & Garrison Permit Post (flagstone)
	k.arc("sb.flag", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(-0.5), _wrad(2.5), 0.0, 0.35, 6, {"under": "sb.anc.conc"})
	# Wedge 3: Licence Gate (travertine)
	k.arc("sb.f.trav", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(2.5), _wrad(3.5), 0.0, 0.35, 2, {"under": "sb.anc.conc"})
	# Wedges 4..5: Sorting Floor & Assay Hall (heavy basalt/travertine flagstone)
	k.arc("sb.flag", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(3.5), _wrad(5.5), 0.0, 0.35, 4, {"under": "sb.anc.conc"})
	# Wedge 6: Register (warm cedar boards)
	k.arc("sb.f.board", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(5.5), _wrad(6.5), 0.0, 0.35, 2, {"under": "sb.anc.conc"})
	# Wedges 7..8: HALL OF THE DEVICE (frost-tide shader floor!)
	k.arc("sb.frost.floor", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, a_hall0, a_hall1, 0.0, 0.35, 8, {"under": "sb.anc.conc"})
	# Wedge 9: Vitrines (travertine)
	k.arc("sb.f.trav", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(8.5), _wrad(9.5), 0.0, 0.35, 2, {"under": "sb.anc.conc"})
	# Wedges 10..12: Devising Workshop & Factor's Room (warm timber boards)
	k.arc("sb.f.board", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(9.5), _wrad(12.5), 0.0, 0.35, 6, {"under": "sb.anc.conc"})
	# Wedges 13..14: Millstone Tea House (travertine)
	k.arc("sb.f.trav", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(12.5), _wrad(14.5), 0.0, 0.35, 4, {"under": "sb.anc.conc"})
	# Wedges 15..17: Lift Crew & Toll (flagstone)
	k.arc("sb.flag", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(14.5), _wrad(17.5), 0.0, 0.35, 6, {"under": "sb.anc.conc"})
	# Wedges 18..24: Gutted Ruin Arc beyond Last Lamp (extended cleanly to seal doorway corner slivers!)
	k.arc("sb.f.ash", Vector2.ZERO, SbiPlan.T3_R_IN - 0.5, SbiPlan.T3_R_OUT + 0.5, _wrad(17.3), a_gut1, 0.0, 0.35, 16, {"under": "sb.anc.conc"})

	# Upper Ring Ceilings (tucked cleanly inside outer wall fascia T3_R_OUT + 0.08 so coffers NEVER peek outside in 01!)
	k.arc("sb.anc.conc", Vector2.ZERO, SbiPlan.T3_R_IN - 0.2, SbiPlan.T3_R_OUT + 0.08, a_pub0, a_hall0, 4.95, 0.35, 16, {"under": "sb.coff", "edge": "sb.brz", "outer": true, "solid": false})
	k.arc("sb.anc.conc", Vector2.ZERO, SbiPlan.T3_R_IN - 0.2, SbiPlan.T3_R_OUT + 0.08, a_hall1, a_pub1, 4.95, 0.35, 18, {"under": "sb.coff", "edge": "sb.brz", "outer": true, "solid": false})
	# Continuous East Cloister soffit roof across ALL 18 wedges (connects EVERY green cloister column cleanly — zero sky-poking columns!)
	k.arc("sb.anc.conc", Vector2.ZERO, SbiPlan.T3_R_CLOISTER - 0.15, SbiPlan.T3_R_IN + 0.20, a_pub0, a_pub1, 4.95, 0.35, 36, {"under": "sb.coff", "edge": "sb.brz", "outer": false, "solid": false})
	# Gutted ruin arc ceiling (bare concrete at y = 3.2 m + dead black light strips)
	k.arc("sb.anc.conc", Vector2.ZERO, SbiPlan.T3_R_IN, SbiPlan.T3_R_OUT, _wrad(17.5), a_gut1, 3.45, 0.35, 14, {"under": "sb.scorch", "solid": false})
	for wi in range(18, 25):
		var p_strip := _p3(33.5, _wdeg(wi), 3.08)
		k.push(k.at(p_strip, -_wrad(wi)))
		k.bx("sb.anc.dead", -0.18, -0.04, -2.6, 0.18, 0.02, 2.6, 0.0)
		k.pop()

	# East Cloister Floor (r = 25.4..27.3, wedges 0..17, leaving a clean stair slot at wedge 6.5!)
	k.arc("sb.f.court", Vector2.ZERO, SbiPlan.T3_R_CLOISTER, SbiPlan.T3_R_IN, _wrad(-0.5), _wrad(6.15), 0.0, 0.30, 14, {"under": "sb.anc.conc", "edge": "sb.sand"})
	k.arc("sb.f.court", Vector2.ZERO, SbiPlan.T3_R_CLOISTER, SbiPlan.T3_R_IN, _wrad(6.85), a_pub1, 0.0, 0.30, 22, {"under": "sb.anc.conc", "edge": "sb.sand"})
	# Cloister cable balustrade overlooking the Sunken Garden (broken only at the garden stair head!)
	for wi in range(0, 18):
		if wi == 6:
			continue
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		if wi == 5:
			a1 = _wdeg(6.15)
		elif wi == 7:
			a0 = _wdeg(6.85)
		J.cable_rail(k, _p3(25.55, a0, 0.0), _p3(25.55, a1, 0.0), 1.05, true)

	# ================================================================== 2. WEST ARCADE & EAST CLOISTER COLONNADES (SCRAP XANADU)
	# West facade wall at r = 39.7: dressed verdigris/girder columns, Scrap Xanadu courses, doors & bronze grilles
	var west_doors := {0: 3.4, 1: 1.6, 3: 2.6, 4: 2.8, 6: 1.8, 7: 3.2, 8: 3.2, 9: 2.4, 13: 2.4, 15: 2.2}
	for wi in range(0, 18):
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		var p0 := _p2(SbiPlan.T3_R_OUT, a0)
		var p1 := _p2(SbiPlan.T3_R_OUT, a1)
		var seg_l := p0.distance_to(p1)
		# Dressed Scrap Xanadu column at each wedge boundary (verdigris on Devisers house 3..12, girder on wings)
		var cstyle := "verd" if (wi >= 3 and wi <= 13) else "girder"
		J.column(k, Vector3(p0.x, 0.0, p0.y), 4.6, 0.30, cstyle, true)
		var ops: Array = []
		if west_doors.has(wi):
			var dw: float = west_doors[wi]
			var is_win := (wi == 6 or wi == 9)
			ops.append({
				"s": seg_l * 0.5, "w": dw, "h": 1.65 if is_win else 3.25, "y": 1.05 if is_win else 0.0,
				"head": "lancet" if (wi >= 3 and wi <= 12) else "flat", "rise": 0.65, "n": 4, "even": true,
				"shut": is_win,
			})
			# Add bronze jali grille bars across Vitrines window (wedge 9)
			if wi == 9:
				var wm := (p0 + p1) * 0.5
				var wy := atan2(-(p1.y - p0.y), p1.x - p0.x)
				k.push(k.at(Vector3(wm.x, 1.05, wm.y), wy))
				for bi in 9:
					var bx0 := lerpf(-dw * 0.45, dw * 0.45, float(bi) / 8.0)
					k.bx("sb.brz", bx0 - 0.018, 0.0, -0.26, bx0 + 0.018, 1.65, -0.20, 0.002)
				k.pop()
		# Outer wall (Scrap Xanadu pale wash + teal/red recessed dado, backed by clean plaster inside, watertight -0.35..4.95)
		var wkey := "sb.wash" if (wi >= 3 and wi <= 12) else "sb.anc.pan"
		var bkey := "sb.wash.warm" if (wi >= 3 and wi <= 14) else "sb.wash"
		k.wall(wkey, p0, p1, 0.44, -0.35, 4.95, ops, {"at": Vector2.ZERO, "back": true, "backkey": bkey, "revkey": "sb.teal" if (wi >= 3 and wi <= 12) else "sb.sand"})
		# Horizontal bronze string course & carved twig frieze above arcade
		var pm := (p0 + p1) * 0.5
		var wyaw := atan2(-(p1.y - p0.y), p1.x - p0.x)
		k.push(k.at(Vector3(pm.x, 0.0, pm.y), wyaw))
		k.bx("sb.brz", -seg_l * 0.5, 4.42, -0.52, seg_l * 0.5, 4.62, 0.08, 0.01)
		if wi >= 3 and wi <= 12:
			k.bx("sb.twig", -seg_l * 0.46, 3.85, -0.48, seg_l * 0.46, 4.35, -0.42, 0.004)
		k.pop()
	J.column(k, _p3(SbiPlan.T3_R_OUT, _wdeg(17.5), 0.0), 4.6, 0.30, "girder", true)

	# Canonical Xanadui Abugida Plaques on the West Facade (ZERO English!)
	var _place_west_plaque := func(sign_key: String, w_idx: float, y: float, pw := 2.4, ph := 0.88) -> void:
		var deg := _wdeg(w_idx)
		var pos := _p3(SbiPlan.T3_R_OUT + 0.52, deg, y)
		var yaw := atan2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
		J.plaque(k, sign_key, pos, yaw, pw, ph)
	_place_west_plaque.call("sb.sign.devisers", 7.5, 4.05, 3.2, 1.05)
	_place_west_plaque.call("sb.sign.licence", 3.0, 3.75, 2.2, 0.78)
	_place_west_plaque.call("sb.sign.register", 6.32, 3.55, 1.95, 0.72)

	# East Ring Wall (r = 27.3, facing the Cloister & Sunken Garden)
	var east_doors := {0: 2.6, 3: 1.8, 7: 2.4, 8: 2.4, 10: 1.8, 13: 2.0}
	for wi in range(0, 18):
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		var p0 := _p2(SbiPlan.T3_R_IN, a0)
		var p1 := _p2(SbiPlan.T3_R_IN, a1)
		var seg_l := p0.distance_to(p1)
		# Cloister columns at r = 25.65
		J.column(k, _p3(25.65, a0, 0.0), 4.55, 0.22, "verd" if (wi >= 3 and wi <= 13) else "girder", true)
		var ops: Array = []
		if east_doors.has(wi):
			ops.append({"s": seg_l * 0.5, "w": east_doors[wi], "h": 3.0, "y": 0.0, "head": "lancet", "rise": 0.55, "n": 4, "even": true})
		elif wi != 5:
			# Keep Wedge 5 (Assay Hall) east wall solid masonry behind the Assay Furnace!
			ops.append({"s": seg_l * 0.5, "w": 1.6, "h": 1.5, "y": 1.15, "head": "flat", "shut": true})
		k.wall("sb.wash", p0, p1, 0.36, -0.35, 4.95, ops, {"at": _p2(34.0, _wdeg(wi)), "back": true, "backkey": "sb.wash.warm", "revkey": "sb.wood"})
	# Gutted ruin outer & inner shell walls (wedges 18..24, watertight -0.35..3.50) + scorched debris inside
	for wi in range(18, 25):
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		k.wall("sb.scorch", _p2(SbiPlan.T3_R_OUT, a0), _p2(SbiPlan.T3_R_OUT, a1), 0.45, -0.35, 3.50, [], {"at": Vector2.ZERO})
		k.wall("sb.scorch", _p2(SbiPlan.T3_R_IN, a0), _p2(SbiPlan.T3_R_IN, a1), 0.45, -0.35, 3.50, [], {"at": _p2(34.0, _wdeg(wi))})
		if wi <= 21:
			# Fallen charred joists & ash rubble visible just past the Last Lamp doorway
			var rp := _p3(31.2 + float(wi % 2) * 3.8, _wdeg(wi), 0.0)
			k.push(k.at(rp, -_wrad(wi) + 0.35 * float(wi)))
			k.bx("sb.char", -1.4, 0.0, -0.14, 1.4, 0.24, 0.14, 0.015)
			k.bx("sb.ash", -0.85, 0.0, 0.45, 0.95, 0.32, 1.15, 0.04)
			k.pop()
	# End wall shutting off the unlit outcasts' drum beyond wedge 24
	k.wall("sb.anc.conc", _p2(SbiPlan.T3_R_IN, _wdeg(24.5)), _p2(SbiPlan.T3_R_OUT, _wdeg(24.5)), 0.55, -0.35, 3.50, [], {"at": _p2(33.5, _wdeg(22.0))})

	# Radial Partition Walls between upper rooms (Rule of the Hand's Breadth; border wall at 17.5 rises full 4.95 m to seal transom!)
	var part_wedges := [0.5, 2.5, 3.5, 4.5, 5.5, 6.5, 8.5, 9.5, 11.5, 12.5, 14.5, 17.5]
	for w_sep: float in part_wedges:
		var deg := _wdeg(w_sep)
		var p_in := _p2(SbiPlan.T3_R_IN - 0.12, deg)
		var p_out := _p2(SbiPlan.T3_R_OUT + 0.12, deg)
		var L := p_in.distance_to(p_out)
		var is_border := absf(w_sep - 17.5) < 0.05
		var dw := 2.6 if (absf(w_sep - 6.5) < 0.05 or absf(w_sep - 8.5) < 0.05) else 2.1
		var ops := [{"s": L * 0.5, "w": dw, "h": 2.72 if not is_border else 2.65, "y": 0.0, "head": "lancet" if not is_border else "flat", "rise": 0.42, "n": 3, "even": true}]
		var wk := "sb.anc.conc" if is_border else "sb.wash.warm"
		k.wall(wk, p_in, p_out, 0.32, -0.35, 4.95, ops, {"at": _p2(33.5, _wdeg(w_sep - 0.5)), "back": true, "backkey": "sb.scorch" if is_border else "sb.wash", "revkey": "sb.iron" if is_border else "sb.wood.d"})
		if is_border:
			# Last Lamp unique T3 Xanadui plaque & bright tended bracket lamp flush on the Wedge 17 face, oriented toward Wedge 16!
			var lyaw := atan2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg)))
			var lp := _p3(31.1, deg - 0.18, 2.35)
			var omni_p := J.wall_lamp(k, lp, lyaw, "flame")
			var ll: Light3D = z.call("omni", omni_p, Color(1.0, 0.72, 0.34), 3.0, 13.0, {"att": 1.35, "name": "LastLamp_T3"})
			z.call("lit", ll, "always")
			J.plaque(k, "sb.sign.lastlamp.t3", _p3(36.0, deg - 0.18, 2.42), lyaw, 1.72, 0.66)

	# ================================================================== 3. HALL OF THE DEVICE (WEDGES 7-8 SHOWPIECE!)
	# Bronze-ribbed translucent glass dome rising from y = 4.6 m to 9.4 m over hall_c!
	var dome_r := 5.95
	var dome_base_y := 4.55
	var dome_h := 4.85
	# Circular drum collar with verdigris panels & bronze cornice (strictly inside the Hall footprint — zero exterior spandrel poke-through!)
	k.push(k.at(hall_c))
	k.lathe("sb.verd", PackedVector2Array([Vector2(dome_r + 0.16, dome_base_y - 0.22), Vector2(dome_r + 0.16, dome_base_y + 0.32), Vector2(dome_r - 0.04, dome_base_y + 0.32), Vector2(dome_r - 0.04, dome_base_y - 0.22)]), 32, 0.0, TAU, true)
	k.lathe("sb.brz", PackedVector2Array([Vector2(dome_r + 0.26, dome_base_y + 0.24), Vector2(dome_r + 0.26, dome_base_y + 0.42), Vector2(dome_r - 0.12, dome_base_y + 0.42), Vector2(dome_r - 0.12, dome_base_y + 0.24)]), 32, 0.0, TAU, true)
	# Glass dome cupola (32-seg smooth lathe profile inward + outward, non-shadow-casting `sb.glass.dome`)
	var dprof := PackedVector2Array()
	for i in 15:
		var t := float(i) / 14.0
		var ang := t * PI * 0.46
		var rr := maxf(0.95, cos(ang) * dome_r)
		var yy := dome_base_y + 0.36 + sin(ang) * dome_h
		dprof.append(Vector2(rr, yy))
	k.lathe("sb.glass.dome", dprof, 32, 0.0, TAU, true)
	k.lathe("sb.glass.dome", dprof, 32, 0.0, TAU, false)
	# 12 curved cast-bronze meridian ribs + 2 horizontal purlin rings + upper crown lantern ring
	for ri in 12:
		var a := float(ri) * TAU / 12.0
		var rpts := PackedVector3Array()
		for i in 15:
			var t := float(i) / 14.0
			var ang := t * PI * 0.46
			var rr := maxf(0.95, cos(ang) * (dome_r - 0.05))
			var yy := dome_base_y + 0.34 + sin(ang) * dome_h
			rpts.append(Vector3(cos(a) * rr, yy, sin(a) * rr))
		k.tube("sb.brz", rpts, 0.075, 6)
	for purlin_t: float in [0.34, 0.68]:
		var pang := purlin_t * PI * 0.46
		var pr := maxf(0.95, cos(pang) * (dome_r - 0.06))
		var py := dome_base_y + 0.34 + sin(pang) * dome_h
		k.lathe("sb.brz", PackedVector2Array([Vector2(pr - 0.05, py - 0.04), Vector2(pr + 0.05, py - 0.04), Vector2(pr + 0.05, py + 0.04), Vector2(pr - 0.05, py + 0.04)]), 32)
	k.lathe("sb.brz", PackedVector2Array([Vector2(0.86, dome_base_y + dome_h + 0.14), Vector2(1.14, dome_base_y + dome_h + 0.14), Vector2(1.14, dome_base_y + dome_h + 0.46), Vector2(0.86, dome_base_y + dome_h + 0.46)]), 24)
	k.pop()

	# EXACT watertight coffered corner spandrels around the circular glass dome (strictly inside Hall walls — ZERO sky triangles & ZERO exterior poke-through!)
	var hc2 := Vector2(hall_c.x, hall_c.z)
	var sp_n := 48
	var sp_in := PackedVector2Array()
	var sp_out := PackedVector2Array()
	for si in sp_n:
		var th := TAU * float(si) / float(sp_n)
		var dv := Vector2(cos(th), sin(th))
		sp_in.append(hc2 + dv * (dome_r - 0.04))
		var t_lo := dome_r
		var t_hi := 15.0
		for _bi in 16:
			var tm := (t_lo + t_hi) * 0.5
			var pt := hc2 + dv * tm
			var pr := pt.length()
			var pa := atan2(pt.y, pt.x)
			if pa < 0.0:
				pa += TAU
			if pr >= SbiPlan.T3_R_IN - 0.05 and pr <= SbiPlan.T3_R_OUT + 0.05 and pa >= a_hall0 and pa <= a_hall1:
				t_lo = tm
			else:
				t_hi = tm
		sp_out.append(hc2 + dv * t_lo)
	for si in sp_n:
		var sj := (si + 1) % sp_n
		var i0 := sp_in[si]
		var i1 := sp_in[sj]
		var o0 := sp_out[si]
		var o1 := sp_out[sj]
		k.quad("sb.coff", Vector3(i0.x, 4.60, i0.y), Vector3(o0.x, 4.60, o0.y), Vector3(o1.x, 4.60, o1.y), Vector3(i1.x, 4.60, i1.y), Vector3.DOWN)
		k.quad("sb.anc.conc", Vector3(i0.x, 4.95, i0.y), Vector3(i1.x, 4.95, i1.y), Vector3(o1.x, 4.95, o1.y), Vector3(o0.x, 4.95, o0.y), Vector3.UP)

	# ---- THE UN-THAWING FROSTED ANCIENT VESSEL at hall_c ----
	k.push(k.at(hall_c))
	# Sunken travertine collar, stepped dark-alloy floor seal (kills night white floor ring leak!) & dry bronze drain
	k.lathe("sb.trav", PackedVector2Array([Vector2(1.52, 0.0), Vector2(1.52, 0.14), Vector2(1.26, 0.14), Vector2(1.20, 0.02), Vector2(0.0, 0.02)]), 32)
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(1.24, 0.02), Vector2(1.24, 0.22), Vector2(1.06, 0.26), Vector2(0.98, 0.26), Vector2(0.98, 0.02)]), 36)
	k.lathe("sb.brz", PackedVector2Array([Vector2(1.26, 0.02), Vector2(1.44, 0.02), Vector2(1.44, 0.045), Vector2(1.26, 0.045)]), 24)
	# Sculpted Ancient alloy bell vessel (2.56 m tall) with dark machined waist/crown collars + frosted alloy casing!
	var vprof := PackedVector2Array([
		Vector2(0.0, 0.04), Vector2(0.98, 0.04), Vector2(1.06, 0.18), Vector2(0.96, 0.48), Vector2(0.82, 0.88),
		Vector2(0.66, 1.32), Vector2(0.70, 1.44), Vector2(0.67, 1.54), Vector2(0.78, 1.94), Vector2(0.72, 2.26),
		Vector2(0.50, 2.46), Vector2(0.24, 2.54), Vector2(0.0, 2.56)
	])
	k.lathe("sb.frost.vessel", vprof, 36)
	# Precision dark Ancient alloy cryo-flange collars & machined top instrument cap + 6 tapered cryo-fins!
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(0.88, 0.62), Vector2(0.96, 0.64), Vector2(0.96, 0.72), Vector2(0.84, 0.74)]), 36)
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(0.64, 1.34), Vector2(0.76, 1.36), Vector2(0.76, 1.52), Vector2(0.64, 1.54)]), 36)
	k.lathe("sb.brz", PackedVector2Array([Vector2(0.73, 1.40), Vector2(0.79, 1.41), Vector2(0.79, 1.47), Vector2(0.73, 1.48)]), 36)
	k.lathe("sb.anc.dark", PackedVector2Array([Vector2(0.42, 2.40), Vector2(0.56, 2.42), Vector2(0.56, 2.52), Vector2(0.30, 2.60), Vector2(0.0, 2.62)]), 36)
	for fi in 6:
		var fa := float(fi) * TAU / 6.0
		var fpts := PackedVector3Array([
			Vector3(cos(fa) * 1.04, 0.20, sin(fa) * 1.04),
			Vector3(cos(fa) * 0.85, 0.88, sin(fa) * 0.85),
			Vector3(cos(fa) * 0.71, 1.44, sin(fa) * 0.71),
			Vector3(cos(fa) * 0.80, 1.96, sin(fa) * 0.80),
			Vector3(cos(fa) * 0.54, 2.46, sin(fa) * 0.54),
		])
		k.tube("sb.anc.dark", fpts, 0.028, 6)
	# Bronze inspection rail posts with cast floor shoes (6 stanchions at r = 2.55 m) linked by smooth 7-segment draped maroon rope!
	for pi in 6:
		var a0 := float(pi) * TAU / 6.0 + 0.3
		var a1 := float((pi + 1) % 6) * TAU / 6.0 + 0.3
		var p0 := Vector3(cos(a0) * 2.55, 0.74, sin(a0) * 2.55)
		var p1 := Vector3(cos(a1) * 2.55, 0.74, sin(a1) * 2.55)
		k.bx("sb.brz", p0.x - 0.068, 0.0, p0.z - 0.068, p0.x + 0.068, 0.07, p0.z + 0.068, 0.008, "b")
		k.bx("sb.brz", p0.x - 0.032, 0.07, p0.z - 0.032, p0.x + 0.032, 0.82, p0.z + 0.032, 0.006, "b")
		var rpts := PackedVector3Array()
		for ri in 9:
			var t := float(ri) / 8.0
			var sag := 4.0 * t * (1.0 - t) * 0.17
			rpts.append(p0.lerp(p1, t) - Vector3(0.0, sag, 0.0))
		k.tube("sb.rope.m", rpts, 0.018, 6)
	k.sol_cyl(Vector3.ZERO, 1.15, 2.60)
	# Slatted wooden shipping crate holding the unpacked 10th Brink Mirror (visible silvered glass & brass yoke inside!)
	k.push(k.at(Vector3(-3.2, 0.0, 1.95), 0.22))
	k.bx("sb.timber", -0.72, 0.0, -0.52, 0.72, 0.10, 0.52, 0.008, "b")
	for cx: float in [-0.66, 0.66]:
		for cz: float in [-0.46, 0.46]:
			k.bx("sb.timber", cx - 0.05, 0.10, cz - 0.05, cx + 0.05, 1.24, cz + 0.05, 0.005)
	for sy: float in [0.32, 0.74, 1.12]:
		k.bx("sb.timber", -0.72, sy, -0.52, 0.72, sy + 0.10, -0.46, 0.004)
		k.bx("sb.timber", -0.72, sy, 0.46, 0.72, sy + 0.10, 0.52, 0.004)
		k.bx("sb.timber", -0.72, sy, -0.46, -0.66, sy + 0.10, 0.46, 0.004)
		k.bx("sb.timber", 0.66, sy, -0.46, 0.72, sy + 0.10, 0.46, 0.004)
	# Visible gleaming bronze mirror yoke & silver glass leaning inside the open-slat crate!
	k.bx("sb.brz", -0.54, 0.12, -0.06, 0.54, 1.16, 0.06, 0.008)
	k.bx("sb.mirror", -0.46, 0.20, 0.06, 0.46, 1.08, 0.11, 0.002)
	k.sol_box(-0.74, 0.0, -0.54, 0.74, 1.26, 0.54)
	k.pop()
	k.pop()

	# Interactive 10th Mirror Crate toggle (sets `mirror.tenth` flag & lights 10th floor ring!)
	z.call("use", hall_c + Vector3(-3.2, 0.9, 2.0), "Unpack the tenth brink mirror", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		var on := not bool(h.call("has", "mirror.tenth"))
		h.call("set_flag", "mirror.tenth", on)
		SbiMats.update_hour(float(h.get("sim_hour")), on)
		h.call("toast", "The Tenth Mirror", "Brass yokes oiled and ready for the brink. On the travertine floor the tenth chalk ring waits for one more beam." if on else "Canvas lashed back over the glass.", 5.5)
		return true, {"sub": "crated bronze mirror frame", "reach": 3.0})

	# ---- MORNING 9-MIRROR SUNBEAM (47 deg down from SSE onto the vessel!) ----
	# SSE direction in mount-local (+x = south, -z = east): dir_to_mirrors = (+0.58, +0.73, -0.36)
	var mirror_src := hall_c + Vector3(7.6, 9.6, -4.7)
	var beam_l: SpotLight3D = z.call("spot", mirror_src, hall_c + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.94, 0.82), 6.2, 26.0, 24.0, {"shadow": true, "att": 0.72, "fog": 0.0, "name": "HallMirrorBeam"})
	z.call("lit", beam_l, "mirror", 0.0)
	# Drawn volumetric sunlight column landing cleanly on the frosted vessel!
	var beam_dir := (hall_c + Vector3(0.0, 0.6, 0.0) - mirror_src).normalized()
	var beam_up := -beam_dir
	var beam_x := beam_up.cross(Vector3.FORWARD).normalized()
	var beam_z := beam_x.cross(beam_up).normalized()
	var beam_xf := Transform3D(Basis(beam_x, beam_up, beam_z), hall_c + Vector3(0.0, 0.2, 0.0))
	z.call("fall", "HallSunColumn", hall_c, Vector2(0.0, 2.35), Vector2(10.2, 1.45), beam_l, {"xf": beam_xf, "k": 0.018, "dust": 0.45, "e": 0.75})
	z.call("dust", hall_c + Vector3(0.0, 3.2, 0.0), Vector3(7.5, 5.5, 7.5), 110, Color(1.0, 0.96, 0.88), 0.015)

	# Gentle jerky mirror-beam dip (L3 lift car passing across one of the 9 brink mirror lines)
	var beam_state := {"t": 0.0, "base_e": 6.2}
	z.call("tick", func(dt: float) -> void:
		if not is_instance_valid(beam_l) or not beam_l.visible:
			return
		beam_state["t"] = float(beam_state["t"]) + dt
		var cyc := fposmod(float(beam_state["t"]), 14.0)
		var dip := 1.0 - 0.14 * smoothstep(6.0, 6.4, cyc) * (1.0 - smoothstep(7.2, 7.6, cyc))
		var h_cur: float = float(z.get("host").get("sim_hour"))
		var mk := smoothstep(6.8, 8.2, h_cur) * (1.0 - smoothstep(11.4, 12.6, h_cur))
		beam_l.light_energy = float(beam_state["base_e"]) * mk * dip)

	# ================================================================== 4. FURNISH ALL T3 UPPER ROOMS (WEDGES 1..17)
	var _room_c := func(w: float, r := 33.5, y := 0.0) -> Vector3:
		return _p3(r, _wdeg(w), y)
	var _room_yaw := func(w: float) -> float:
		return -_wrad(w)

	# Wedges 1-2: Garrison Permit Post (electric post lamp, guard desk, benches)
	J.clerk_desk(k, _room_c.call(1.5, 34.0), _room_yaw.call(1.5) + PI * 0.5)
	J.bench(k, _room_c.call(1.2, 30.2), _room_yaw.call(1.2))
	J.bench(k, _room_c.call(2.0, 30.2), _room_yaw.call(2.0))
	var gp_o := J.lantern(k, _room_c.call(1.5, 33.5, 3.65), 0.90, "elec")
	z.call("lit", z.call("omni", gp_o, Color(0.86, 0.92, 1.0), 1.6, 11.0, {"att": 1.35}), "always")

	# Wedge 3: LICENCE GATE (9 flame oil lanterns, timber gate rail, waiting benches, licence lectern, bookcase, mask & cold lamp pledge!)
	J.clerk_desk(k, _room_c.call(3.0, 31.2), _room_yaw.call(3.0) + PI * 0.5)
	J.bookcase(k, _room_c.call(3.38, 29.2), _room_yaw.call(3.38) + PI, 1.75, 2.45)
	J.strongbox(k, _room_c.call(2.68, 30.8), _room_yaw.call(2.68) + 0.3)
	J.rope_coil(k, _room_c.call(3.30, 36.8), 0.4, "sb.rope.m")
	J.cable_rail(k, _room_c.call(2.70, 32.8), _room_c.call(2.96, 32.8), 1.02, false)
	J.bench(k, _room_c.call(2.8, 36.2), _room_yaw.call(2.8) - PI * 0.5)
	J.bench(k, _room_c.call(3.2, 36.2), _room_yaw.call(3.2) - PI * 0.5)
	for li in 9:
		var lr := 29.6 + float(li % 3) * 3.8
		var lw := 2.75 + float(li / 3) * 0.25
		var lp := J.lantern(k, _room_c.call(lw, lr, 3.55), 0.98, "flame")
		if li == 4 or li == 1 or li == 7:
			z.call("lit", z.call("omni", lp, Color(1.0, 0.72, 0.36), 1.65 if li != 4 else 2.1, 11.5, {"att": 1.38}), "always")
	# Interactive Licence & Delve Kit Pledge at Licence Gate
	z.call("use", _room_c.call(3.0, 31.6, 1.15), "Sign Licence & pledge Devisers' Mask", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		var inv: RefCounted = h.get("touch").get("inv")
		var had := bool(h.call("has", "mask.deviser"))
		if not had:
			h.call("set_flag", "mask.deviser", true)
			h.call("set_flag", "licence.t3", true)
			if inv != null:
				inv.call("add", "sb_licence_chit", 1)
				inv.call("add", "sb_deviser_mask", 1)
				inv.call("add", "sb_cold_lamp", 1)
			h.call("toast", "Licence & Mask Issued", "The clerk stamps your linen chit and hands over a vinegar-steeped felt mask and a hired cold lamp. Keep your brass oil lamp lit in the Burned Run — a flame warns of bad air; cold moonglass never does.", 8.5)
		else:
			var cold := not bool(h.call("has", "lamp.cold"))
			h.call("set_flag", "lamp.cold", cold)
			h.call("toast", "Switched Delve Lamp", "Carrying the Devisers' steady cold moonglass lamp (bright, gives NO bad-air flame warning)." if cold else "Carrying your brass sesame-oil lantern (dims low before stale air).", 5.5)
		return true, {"sub": "Licence Gate lectern", "reach": 3.2})

	# Wedge 4: Sorting Floor (8 sturdy sorting trestles + bean/salvage sacks)
	for row in 2:
		for col in 3:
			var sr := 29.8 + float(col) * 3.4
			var sw := 3.72 + float(row) * 0.56
			J.trestle_table(k, _room_c.call(sw, sr), _room_yaw.call(sw), 1.9, 0.85, 0.80, "sb.timber")
	J.bean_sack(k, _room_c.call(4.2, 37.8), 0.4)
	J.bean_sack(k, _room_c.call(3.8, 37.9), 1.8)
	var sp_o := J.lantern(k, _room_c.call(4.0, 33.5, 3.60), 0.92, "flame")
	z.call("lit", z.call("omni", sp_o, Color(1.0, 0.72, 0.36), 2.1, 12.5, {"att": 1.35}), "always")

	# Wedge 5: Assay Hall (3 brass balances + open-hearth brick-and-iron assay furnace + ledger shelf!)
	J.assay_balance(k, _room_c.call(4.78, 31.2), _room_yaw.call(4.78), 0.08)
	J.assay_balance(k, _room_c.call(5.00, 34.0), _room_yaw.call(5.00), -0.04)
	J.assay_balance(k, _room_c.call(5.22, 36.8), _room_yaw.call(5.22), 0.11)
	var f_rad := _wrad(5.0)
	var furn_o := J.assay_furnace(k, _room_c.call(5.0, 28.45), atan2(cos(f_rad), sin(f_rad)))
	z.call("lit", z.call("omni", furn_o, Color(1.0, 0.46, 0.16), 3.4, 12.5, {"att": 1.40}), "always")
	J.bookcase(k, _room_c.call(5.32, 29.8), _room_yaw.call(5.32) + PI, 1.65, 2.45)

	# Wedge 6: Register (6 clerks' desks, tall bookcases, licence ledger)
	for di in 3:
		J.clerk_desk(k, _room_c.call(5.78, 30.2 + float(di) * 3.1), _room_yaw.call(5.78))
		J.clerk_desk(k, _room_c.call(6.22, 30.2 + float(di) * 3.1), _room_yaw.call(6.22) + PI)
	J.bookcase(k, _room_c.call(6.0, 28.1), _room_yaw.call(6.0) + PI * 0.5, 2.2, 2.8)
	var rg_o := J.lantern(k, _room_c.call(6.0, 33.5, 3.60), 0.92, "flame")
	z.call("lit", z.call("omni", rg_o, Color(1.0, 0.72, 0.36), 2.1, 12.5, {"att": 1.35}), "always")

	# Hall of the Device night lanterns (4 warm corner lanterns so the Hall glows jewel-like at night!)
	for hc_w: float in [6.85, 8.15]:
		for hc_r: float in [29.4, 37.6]:
			var ho := J.lantern(k, _room_c.call(hc_w, hc_r, 3.65), 0.85, "flame")
			var hl: Light3D = z.call("omni", ho, Color(1.0, 0.70, 0.34), 2.2, 13.5, {"att": 1.35})
			z.call("lit", hl, "night", 0.35)

	# Wedge 9: The Vitrines (5 bronze-framed museum cabinets, warm gallery light)
	for vi in 5:
		var vr := 29.5 + float(vi) * 2.1
		var vw := 8.82 if (vi % 2 == 0) else 9.18
		J.vitrine(k, _room_c.call(vw, vr), _room_yaw.call(vw) + (PI if vi % 2 == 1 else 0.0))
	var vt_o := J.lantern(k, _room_c.call(9.0, 33.5, 3.60), 0.92, "flame")
	z.call("lit", z.call("omni", vt_o, Color(1.0, 0.76, 0.42), 2.2, 12.5, {"att": 1.35}), "always")

	# Wedges 10-11: Devising Workshop (8 workbenches, bookcases, grinding wheel)
	for wi in [10, 11]:
		for ri in 3:
			J.trestle_table(k, _room_c.call(float(wi) - 0.22, 30.0 + float(ri) * 3.1), _room_yaw.call(float(wi)), 2.0, 0.86, 0.82)
			J.bench(k, _room_c.call(float(wi) + 0.22, 30.0 + float(ri) * 3.1), _room_yaw.call(float(wi)))
		var wo := J.lantern(k, _room_c.call(float(wi), 33.5, 3.60), 0.92, "flame")
		z.call("lit", z.call("omni", wo, Color(1.0, 0.72, 0.36), 2.1, 12.5, {"att": 1.35}), "always")

	# Wedge 12: Factor's Room (temple rug, desk, bookcases, warm lamp)
	J.clerk_desk(k, _room_c.call(12.0, 33.4), _room_yaw.call(12.0))
	J.bookcase(k, _room_c.call(12.0, 28.4), _room_yaw.call(12.0) + PI * 0.5, 2.2, 2.8)
	J.bookcase(k, _room_c.call(12.0, 38.4), _room_yaw.call(12.0) - PI * 0.5, 2.2, 2.8)
	var fc_o := J.lantern(k, _room_c.call(12.0, 33.5, 3.60), 0.92, "flame")
	z.call("lit", z.call("omni", fc_o, Color(1.0, 0.70, 0.34), 2.1, 12.0, {"att": 1.35}), "always")
	# Opt-in quest hook: Gihon Messenger dispatch delivery ONLY appears when `quest.gihon_messenger` flag is active!
	z.call("use", _room_c.call(12.0, 33.4, 1.15), "Deliver the sealed dispatch from Gihon", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		if not bool(h.call("has", "quest.gihon_messenger")) or bool(h.call("has", "quest.gihon_messenger.delivered")):
			return false
		var inv: RefCounted = h.get("touch").get("inv") if h.get("touch") != null else null
		if inv != null:
			inv.call("remove", "sb_gihon_dispatch", 1)
		h.call("set_flag", "quest.gihon_messenger.delivered", true)
		h.call("toast", "Gihon Dispatch Delivered", "The Factor checks the wax seal without haste, sets a qud tally beside your name, and locks the tube inside the brass ledger box.", 7.0)
		return true, {
			"sub": "quest dispatch for the Factor", "reach": 3.0,
			"when": func() -> bool: return bool(z.get("host").call("has", "quest.gihon_messenger")) and not bool(z.get("host").call("has", "quest.gihon_messenger.delivered")),
		})

	# Wedges 13-14: Millstone Tea House (6-groove millstone table, woven carpet, tea shelving, benches, brass samovar!)
	var tea_c: Vector3 = _room_c.call(13.5, 33.5)
	k.push(k.at(tea_c, _room_yaw.call(13.5)))
	k.bx("sb.rug", -2.8, 0.0, -2.8, 2.8, 0.025, 2.8, 0.005)
	k.pop()
	J.millstone_table(k, tea_c)
	for bi in 4:
		var ba := float(bi) * PI * 0.5 + 0.4
		J.bench(k, tea_c + Vector3(cos(ba) * 2.2, 0.0, sin(ba) * 2.2), -ba + PI * 0.5, 1.65)
	J.bookcase(k, _room_c.call(13.8, 28.4), _room_yaw.call(13.8) + PI * 0.5, 1.85, 2.35)
	J.trestle_table(k, _room_c.call(13.1, 29.0), _room_yaw.call(13.1) + PI * 0.5, 1.8, 0.72, 0.80, "sb.wood")
	J.bean_sack(k, _room_c.call(14.1, 29.4), 1.4)
	var th_o := J.lantern(k, _room_c.call(13.5, 33.5, 3.55), 0.95, "flame")
	z.call("lit", z.call("omni", th_o, Color(1.0, 0.68, 0.30), 2.4, 13.0, {"att": 1.35}), "always")

	# Wedges 15-17: Lift Crew & Toll (coiled ropes, benches, strongboxes)
	J.trestle_table(k, _room_c.call(16.0, 32.5), _room_yaw.call(16.0))
	J.rope_coil(k, _room_c.call(15.4, 35.5), 0.2, "sb.rope.y")
	J.rope_coil(k, _room_c.call(15.8, 36.2), 1.1, "sb.rope.m")
	J.strongbox(k, _room_c.call(16.6, 30.2), _room_yaw.call(16.6))
	var lt_o := J.lantern(k, _room_c.call(16.0, 33.5, 3.55), 0.95, "flame")
	z.call("lit", z.call("omni", lt_o, Color(1.0, 0.72, 0.36), 2.0, 12.5, {"att": 1.35}), "always")

	# Monks' palm-polished patch stone marker on east cloister pier (wedge 10, r = 26.8)
	var mp := _p3(26.85, _wdeg(10.0), 1.25)
	k.push(k.at(mp, -_wrad(10.0)))
	k.bx("sb.gilt", -0.14, -0.12, -0.02, 0.14, 0.12, 0.04, 0.015)
	k.pop()

	# ================================================================== 5. SUNKEN GARDEN (y = -3.18 m) & GARDEN STAIR
	var yg := SbiPlan.T3_Y_COURT
	# Garden flagstone floor on the lid of Burned Drum 4.0 (r = 16.6..26.1, wedges 1..17)
	k.arc("sb.f.court", Vector2.ZERO, SbiPlan.T3_NECK_R, SbiPlan.T3_R_LOW_IN + 0.3, _wrad(0.5), _wrad(17.5), yg, 0.40, 34, {"under": "sb.scorch"})
	# Massive leaning pale Ancient Neck cylinder rising from the centre of the sunken garden (r = 16.6 m)
	var neck_poly := SbiPlan.ngon(32, SbiPlan.T3_NECK_R)
	k.prism("sb.anc", neck_poly, yg, yg + 22.0, {"top": false, "smooth": true})
	k.sol_cyl(Vector3(0.0, yg, 0.0), SbiPlan.T3_NECK_R, 6.0)
	# Sealed bolted oval door on the leaning neck facing west (thick curve-hugging stone surround!)
	k.push(k.at(Vector3(0.0, yg, SbiPlan.T3_NECK_R - 0.18), 0.0))
	k.bx("sb.anc.conc", -1.42, 0.0, -0.45, 1.42, 2.86, 0.32, 0.04, "b")
	k.bx("sb.anc.dark", -1.04, 0.02, 0.24, 1.04, 2.54, 0.38, 0.03)
	for bi in 3:
		k.bx("sb.iron", -1.28, 0.62 + float(bi) * 0.62, 0.35, 1.28, 0.74 + float(bi) * 0.62, 0.46, 0.008)
	k.pop()

	# Bean beds ONLY in the bright western mirror strip (wedges 7..10, cleanly clear of garden stair foot at wedge 6.5!) & shade ferns outside
	for bw: float in [7.3, 8.4, 9.5, 10.6]:
		J.garden_bed(k, _p3(21.2, _wdeg(bw), yg), -_wrad(bw) + PI * 0.5, 3.2, 1.45, "beans")
	for fw: float in [3.5, 4.8, 11.4, 12.8, 14.2]:
		J.garden_bed(k, _p3(21.4, _wdeg(fw), yg), -_wrad(fw) + PI * 0.5, 3.0, 1.35, "ferns")

	# Stone Stair descending from East Cloister (y = 0.0) into Sunken Garden (y = -3.18 m) at wedge 6.5 (r = 25.4 -> 20.0)
	var st_deg := _wdeg(6.5)
	var st_rad := deg_to_rad(st_deg)
	var st_yaw := atan2(-cos(st_rad), -sin(st_rad))
	k.push(k.at(_p3(20.0, st_deg, yg), st_yaw))
	k.stair("sb.trav", 0.0, 0.0, 0.0, 2.2, 3.18 / 18.0, 0.30, 18, {"nose": "sb.brz"})
	# Sleek sloped timber handrails & iron stanchions (keeps garden sightlines wide open!)
	for sx: float in [-1.14, 1.14]:
		for pi in 5:
			var t := float(pi) / 4.0
			var pz := -5.3 * t
			var py := 3.18 * t
			k.bx("sb.iron", sx - 0.028, py, pz - 0.028, sx + 0.028, py + 0.96, pz + 0.028, 0.004)
		k.tube("sb.wood.d", PackedVector3Array([Vector3(sx, 0.96, 0.0), Vector3(sx, 4.14, -5.3)]), 0.036, 8, true)
		k.tube("sb.cable", PackedVector3Array([Vector3(sx, 0.52, 0.0), Vector3(sx, 3.70, -5.3)]), 0.012, 5, true)
		k.sol_box(sx - 0.05, 0.0, -5.4, sx + 0.05, 4.15, 0.0)
	k.pop()

	# ================================================================== 6. LOWER STOREY OF RARE DEVISERS GUILDHOUSE (y = -3.18 m, wedges 4..12)
	var lri := SbiPlan.T3_R_LOW_IN
	var lro := SbiPlan.T3_R_LOW_OUT - 1.1
	# Lower storey floor slab (y = -3.18 m, watertight overshoot + clean hatch opening in wedge 9 Strongroom down to Cellar!)
	k.arc("sb.f.board", Vector2.ZERO, lri - 0.45, lro + 0.55, _wrad(3.4), _wrad(8.65), yg, 0.35, 16, {"under": "sb.anc.conc"})
	k.arc("sb.f.board", Vector2.ZERO, lri - 0.45, lro + 0.55, _wrad(9.35), _wrad(12.6), yg, 0.35, 12, {"under": "sb.anc.conc"})
	# Strongroom outer apron around stair hatch (r = 33.8..lro+0.55 in wedge 9)
	k.arc("sb.flag", Vector2.ZERO, 33.8, lro + 0.55, _wrad(8.65), _wrad(9.35), yg, 0.35, 2, {"under": "sb.anc.conc"})
	k.arc("sb.flag", Vector2.ZERO, lri - 0.45, 28.2, _wrad(8.65), _wrad(9.35), yg, 0.35, 2, {"under": "sb.anc.conc"})
	# Watertight Lower Storey plaster ceiling slab (-0.36..-0.50 m — completely hides upper slab underside & kills ALL ceiling light slits!)
	k.arc("sb.anc.conc", Vector2.ZERO, lri - 0.45, lro + 0.55, _wrad(3.4), _wrad(12.6), -0.36, 0.14, 24, {"under": "sb.wash.warm", "solid": false})

	# Lower storey outer & inner curved walls (watertight yg-0.40 .. -0.05) + garden retaining walls on wings 0..3 & 13..17 (ZERO sky void under far cloister in 07!)
	for wi in range(0, 18):
		if wi >= 4 and wi <= 12:
			continue
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		k.wall("sb.sand", _p2(lri, a0), _p2(lri, a1), 0.42, yg - 0.40, 0.05, [], {"at": Vector2.ZERO, "back": true, "backkey": "sb.anc.conc"})
	var lo_garden_doors := {4: 2.0, 7: 2.4, 8: 2.4, 11: 1.8}
	for wi in range(4, 13):
		var a0 := _wdeg(wi - 0.5)
		var a1 := _wdeg(wi + 0.5)
		var pi0 := _p2(lri, a0)
		var pi1 := _p2(lri, a1)
		var po0 := _p2(lro, a0)
		var po1 := _p2(lro, a1)
		var seg_i := pi0.distance_to(pi1)
		var ops_i: Array = []
		if lo_garden_doors.has(wi):
			ops_i.append({"s": seg_i * 0.5, "w": lo_garden_doors[wi], "h": 2.45, "y": yg, "head": "flat"})
		else:
			ops_i.append({"s": seg_i * 0.5, "w": 1.4, "h": 1.2, "y": yg + 0.95, "head": "flat", "shut": true})
		k.wall("sb.wash", pi0, pi1, 0.36, yg - 0.40, -0.05, ops_i, {"at": _p2(33.5, _wdeg(wi)), "back": true, "backkey": "sb.wash.warm", "revkey": "sb.wood.d"})
		k.wall("sb.anc.conc", po0, po1, 0.45, yg - 0.40, -0.05, [], {"at": Vector2.ZERO})

	# Radial partition walls on Lower Storey (watertight yg-0.40 .. -0.05)
	for w_sep: float in [3.5, 5.5, 6.5, 8.5, 9.5, 12.5]:
		var deg := _wdeg(w_sep)
		var p_in := _p2(lri - 0.14, deg)
		var p_out := _p2(lro + 0.14, deg)
		var L := p_in.distance_to(p_out)
		var is_end := (absf(w_sep - 3.5) < 0.05 or absf(w_sep - 12.5) < 0.05)
		var ops := [] if is_end else [{"s": L * 0.45, "w": 1.8, "h": 2.4, "y": yg, "head": "flat"}]
		k.wall("sb.wash.warm", p_in, p_out, 0.30, yg - 0.40, -0.05, ops, {"at": _p2(33.5, _wdeg(w_sep - 0.5)), "back": true, "backkey": "sb.wash", "revkey": "sb.wood.d"})

	# Lower Storey Furnishings:
	# - Wedges 4-5 (Sealed Store): strongboxes & bean sacks
	for si in 4:
		J.strongbox(k, _p3(31.0 + float(si) * 1.9, _wdeg(4.5), yg), -_wrad(4.5))
		J.bean_sack(k, _p3(30.5 + float(si) * 1.6, _wdeg(5.1), yg), float(si) * 0.9)
	# - Wedge 6 (Archive of Old Books): 6 tall bookcases + clerk reading desk
	for ai in 3:
		J.bookcase(k, _p3(29.8 + float(ai) * 2.8, _wdeg(5.75), yg), -_wrad(5.75), 1.9, 2.55)
		J.bookcase(k, _p3(29.8 + float(ai) * 2.8, _wdeg(6.25), yg), -_wrad(6.25) + PI, 1.9, 2.55)
	# - Wedges 7-8 (Members' Hall & Kitchen): iconic 2.6 m doorless plastered shaft with stone plinth & bronze collars + refectory tables!
	var shaft_c := _p3(32.8, _wdeg(7.5), yg)
	k.prism("sb.wash", SbiPlan.ngon(20, 1.30, 0.0, Vector2(shaft_c.x, shaft_c.z)), yg, -0.10, {"top": false, "smooth": true})
	k.push(k.at(shaft_c))
	k.lathe("sb.trav", PackedVector2Array([Vector2(1.42, 0.0), Vector2(1.42, 0.28), Vector2(1.30, 0.34), Vector2(1.30, 0.0)]), 20)
	k.lathe("sb.brz", PackedVector2Array([Vector2(1.30, 0.34), Vector2(1.36, 0.34), Vector2(1.36, 0.42), Vector2(1.30, 0.42)]), 20)
	k.lathe("sb.brz", PackedVector2Array([Vector2(1.30, 2.62), Vector2(1.38, 2.62), Vector2(1.38, 2.74), Vector2(1.30, 2.74)]), 20)
	k.pop()
	k.sol_cyl(shaft_c, 1.40, 2.95)
	for tw: float in [6.9, 8.1]:
		for tr: float in [30.2, 35.8]:
			J.trestle_table(k, _p3(tr, _wdeg(tw), yg), -_wrad(tw), 2.3, 0.88, 0.78)
			J.bench(k, _p3(tr - 0.85, _wdeg(tw), yg), -_wrad(tw), 2.1)
			J.bench(k, _p3(tr + 0.85, _wdeg(tw), yg), -_wrad(tw), 2.1)
	# - Wedge 9 (Strongroom): heavy iron-bound strongboxes around the Cellar stair hatch
	J.strongbox(k, _p3(36.2, _wdeg(8.8), yg), -_wrad(8.8), 1.1, 0.62, 0.64)
	J.strongbox(k, _p3(36.2, _wdeg(9.2), yg), -_wrad(9.2), 1.1, 0.62, 0.64)
	# - Wedges 10-12 (Apprentices' Dormitory): 12 neat cedar beds
	for dw_i in [10, 11, 12]:
		for br_i in 4:
			var br := 29.5 + float(br_i) * 2.4
			J.bed(k, _p3(br, _wdeg(float(dw_i) + (-0.22 if br_i % 2 == 0 else 0.22)), yg), -_wrad(float(dw_i)))

	# Lower Storey Warm Flame Lanterns (visible brass fixtures right inside Members' Hall motivating the floor reflections!)
	for lw_i: float in [4.5, 6.0, 7.1, 7.9, 9.0, 11.0]:
		var lo := J.lantern(k, _p3(32.8, _wdeg(lw_i), yg + 2.15), 0.58, "flame")
		z.call("lit", z.call("omni", lo, Color(1.0, 0.70, 0.34), 1.85, 12.5, {"att": 1.38}), "always")
	# Members' Hall sideboards & sacks along the outer wall
	J.bookcase(k, _p3(37.6, _wdeg(7.1), yg), -_wrad(7.1) - PI * 0.5, 2.0, 2.35)
	J.bookcase(k, _p3(37.6, _wdeg(7.9), yg), -_wrad(7.9) - PI * 0.5, 2.0, 2.35)
	J.strongbox(k, _p3(36.2, _wdeg(7.5), yg), -_wrad(7.5), 1.0, 0.55, 0.58)

	# ================================================================== 7. THE CELLAR (y = -5.90 m, wedges 7..9) & DOOR INTO BURNED RUN!
	var yc := SbiPlan.T3_Y_CELLAR
	# Watertight Cellar floor (starting cleanly at r = 24.80 to meet plank bridge with ZERO Z-fighting!) & scorched plaster ceiling (no concrete tie-holes!)
	k.arc("sb.flag", Vector2.ZERO, 24.80, 35.8, _wrad(6.3), _wrad(9.9), yc, 0.45, 16, {"under": "sb.anc.conc"})
	k.arc("sb.anc.conc", Vector2.ZERO, 24.2, 35.8, _wrad(6.3), _wrad(8.65), yg - 0.42, 0.12, 12, {"under": "sb.scorch", "solid": false})
	k.arc("sb.anc.conc", Vector2.ZERO, 24.2, 28.2, _wrad(8.65), _wrad(9.9), yg - 0.42, 0.12, 4, {"under": "sb.scorch", "solid": false})
	k.arc("sb.anc.conc", Vector2.ZERO, 33.8, 35.8, _wrad(8.65), _wrad(9.9), yg - 0.42, 0.12, 4, {"under": "sb.scorch", "solid": false})
	# Heavy iron threshold plate cleanly bridging Cellar stone floor and Burned Run plank bridge + mason breach rubble beside jamb!
	k.bx("sb.iron", -1.28, yc, 24.62, 1.28, yc + 0.018, 25.20, 0.004)
	k.bx("sb.sand", -2.25, yc, 25.15, -1.35, yc + 0.34, 25.75, 0.04)
	k.bx("sb.sand", 1.38, yc, 25.20, 2.15, yc + 0.28, 25.68, 0.035)
	# Watertight Cellar outer wall (wedges 6..10 overlapping corners — ZERO far-left daylight leak in 12!) & end walls
	for ci in range(6, 11):
		k.wall("sb.anc.conc", _p2(34.6, _wdeg(ci - 0.4)), _p2(34.6, _wdeg(ci + 0.6)), 0.55, yc - 0.45, yg - 0.04, [], {"at": Vector2.ZERO})
	k.wall("sb.anc.conc", _p2(23.8, _wdeg(6.6)), _p2(35.8, _wdeg(6.6)), 0.55, yc - 0.45, yg - 0.04, [], {"at": _p2(30.0, _wdeg(8.0))})
	k.wall("sb.anc.conc", _p2(23.8, _wdeg(9.6)), _p2(35.8, _wdeg(9.6)), 0.55, yc - 0.45, yg - 0.04, [], {"at": _p2(30.0, _wdeg(8.0))})
	# 3-segment curved Burned Drum 4.0 outer wall at r = 25.05 so the central sandstone breach sits flush at z = +24.95!
	k.wall("sb.anc.conc", _p2(25.05, _wdeg(6.2)), _p2(25.05, 83.5), 0.55, yc - 0.45, yg - 0.04, [], {"at": _p2(31.0, 80.0)})
	var br_p0 := _p2(25.05, 83.5)
	var br_p1 := _p2(25.05, 96.5)
	k.wall("sb.sand", br_p0, br_p1, 0.52, yc - 0.45, yg - 0.04, [
		{"s": br_p0.distance_to(br_p1) * 0.5, "w": 2.1, "h": 2.22, "y": yc, "head": "flat"}
	], {"at": _p2(31.0, 90.0), "back": true, "backkey": "sb.scorch", "revkey": "sb.iron"})
	k.wall("sb.anc.conc", _p2(25.05, 96.5), _p2(25.05, _wdeg(10.0)), 0.55, yc - 0.45, yg - 0.04, [], {"at": _p2(31.0, _wdeg(9.0))})

	# Timber Stair descending from Strongroom (wedge 9, y = -3.18) straight down to Cellar (y = -5.90)!
	# Runs along r = 33.4 -> 28.6 at angle wedge 9.0 (108.66 deg)
	var cs_deg := _wdeg(9.0)
	var cs_rad := deg_to_rad(cs_deg)
	var cs_yaw := atan2(-cos(cs_rad), -sin(cs_rad))
	k.push(k.at(_p3(28.6, cs_deg, yc), cs_yaw))
	k.stair("sb.timber", 0.0, 0.0, 0.0, 1.55, (yg - yc) / 14.0, 0.32, 14, {"nose": "sb.iron", "open": true})
	k.pop()

	# Tended Cellar Last Lamp & unique Burned-Run Xanadui plaque flush on the sandstone breach wall (z = +24.95)!
	var cl_o := J.wall_lamp(k, Vector3(1.55, yc + 1.95, 25.00), 0.0, "flame")
	var cl_l: Light3D = z.call("omni", cl_o, Color(1.0, 0.70, 0.30), 2.8, 10.5, {"shadow": true, "att": 1.35, "name": "LastLamp_Cellar"})
	z.call("lit", cl_l, "always")
	z.call("lights_too", cl_l, ["burned"])
	J.plaque(k, "sb.sign.lastlamp.cellar", Vector3(-1.85, yc + 1.85, 24.98), 0.0, 1.50, 0.58)
	J.strongbox(k, Vector3(4.2, yc, 28.5), 0.4)
	J.bean_sack(k, Vector3(3.1, yc, 28.8), 1.2)

	# ================================================================== 8. EXTERIOR 9 BRINK MIRRORS (HIGH ABOVE SSE BRINK, §18 DEFAULT 6)
	# Visible glancing up SSE from the T3 Western Deck & Sunken Garden!
	var brink_base := Vector3(42.0, 74.0, -32.0)
	for mi in 9:
		var mp_pos := brink_base + Vector3(-18.0 + float(mi) * 4.6, 0.0, -4.0 + float(mi) * 1.4)
		k.push(k.at(mp_pos, deg_to_rad(-34.0)))
		k.bx("sb.girder", -0.25, -2.6, -0.25, 0.25, 2.2, 0.25, 0.02)
		k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(42.0)), Vector3(0.0, 1.6, 0.0)))
		k.bx("sb.brz", -1.45, -1.25, -0.10, 1.45, 1.25, 0.04, 0.02)
		k.bx("sb.mirror", -1.35, -1.15, 0.04, 1.35, 1.15, 0.09, 0.0)
		k.pop()
		k.pop()

	# ================================================================== 9. SEAMLESS POWER-OF-TWO VOXELGI (ZERO DIAGONAL FLOOR/COLUMN GI SEAMS!)
	# One unified 128x16x128 upper GI covers the ENTIRE T3 ring + Deck + Cloister + Hall + Garden seamlessly!
	z.call("bounce", Vector3(0.0, 4.0, 0.0), Vector3(128.0, 16.0, 128.0), {"sub": VoxelGI.SUBDIV_128, "interior": false, "energy": 1.05})
	z.call("bounce", _p3(31.5, _wdeg(8.0), -3.6), Vector3(32.0, 8.0, 24.0), {"more": true, "sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 1.0})

	z.call("probe", Vector3(0.0, 3.2, 14.0), Vector3(96.0, 16.0, 86.0), {"interior": false, "k": 0.95})
	z.call("probe", _p3(31.5, _wdeg(8.0), -3.6), Vector3(30.0, 7.5, 22.0), {"interior": true, "k": 0.90})

	# Room mesh splits for fast frustum culling (150-350 draw calls/room target!)
	k.apart.append(AABB(hall_c - Vector3(9.0, 1.0, 8.0), Vector3(18.0, 12.0, 16.0)))
	k.apart.append(AABB(_p3(33.5, _wdeg(3.0), 0.0) - Vector3(16.0, 1.0, 16.0), Vector3(32.0, 6.0, 32.0)))
	k.apart.append(AABB(_p3(33.5, _wdeg(13.0), 0.0) - Vector3(16.0, 1.0, 16.0), Vector3(32.0, 6.0, 32.0)))
	k.apart.append(AABB(Vector3(-25.0, -7.0, 14.0), Vector3(50.0, 7.0, 30.0)))
