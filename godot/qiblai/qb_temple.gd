extends RefCounted
## THE RAINBOW TEMPLE & GRAND PRISMATIC COUNCIL CHAMBER (`godot/qiblai/qb_temple.gd`).
## Monumental walkable sanctuary at the heart of Qiblai's Sacred Precinct `(0, Y_KORA, 0)`:
##   - Exterior Temple Mountain: stepped ashlar podium (+3.6 m), 4 cardinal ceremonial stairways with
##     prayer-wheel balustrades, 4 columned porticos with canonical Xanadui script lintels, battered
##     white & cinnabar-red tiers, polychrome glazed cornices, 4 gilt corner pavilions, 8 radial Order
##     banners turned toward their monasteries, glowing 8-band prismatic lantern drum, golden lotus dome
##     crowned with the canonical Eight-Spoked Wheel.
##   - Interior Grand Prismatic Council Chamber: octagonal rotunda (R=17.2 m) + walkable outer ambulatory
##     + upper Scribes' Gallery, inlaid Eight-Spoked Broken Wheel floor, 8 distinct Order Prismarch
##     throne/dais alcoves (colored marble, embossed tile reredos, banner, lectern, Order lamp), PLUS
##     the 9th Elevated Empty Sultan's Seat in the North Honor Apse beneath the Damsel mural, 4 rotating
##     monumental sanctuary prayer wheels, volumetric prismatic shafts, and dramatic day/night lighting.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

const PODIUM_H := 3.60          # Floor of Temple & Council Chamber above Kora Square
const PODIUM_HALF := 27.0       # 54 x 54 m podium deck (chamfered octagonal corners)
const STAIR_RUN := 7.60         # 22 treads descending from r=27.0 out to r=34.6 onto Kora Square
const CHAMBER_R := 16.8         # Inner radius of Council Chamber piers
const AMBUL_R := 21.8           # Outer wall radius of walkable octagonal ambulatory
const GAL_Y := 7.40             # Upper Scribes' Gallery floor height above Y_FLOOR
const DRUM_Y0 := 14.60          # Base of Prismatic Stained-Glass Lantern Drum
const DRUM_Y1 := 21.60          # Top of Lantern Drum
const DRUM_R := 10.6            # Inner radius of Octagonal Lantern Drum


static func _oct_poly(r: float, rot := PI / 8.0) -> PackedVector2Array:
	return Parts.reg_poly(8, r, rot)


static func _chamfer_sq(half: float, ch: float) -> PackedVector2Array:
	# Ordered in exact octant phase with `_oct_poly(r, PI/8)` (starting at +22.5° (+h,+c) CCW)
	# so `k.band(_chamfer_sq, _oct_poly)` ALWAYS produces a clean non-crossing octagonal annulus!
	var h := half
	var c := half - ch
	return PackedVector2Array([
		Vector2(h, c), Vector2(c, h), Vector2(-c, h), Vector2(-h, c),
		Vector2(-h, -c), Vector2(-c, -h), Vector2(c, -h), Vector2(h, -c),
	])


static func build(parent: Node3D, mats: QbMats, body: StaticBody3D, y_kora: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "RainbowTemple"
	root.position = Vector3(0.0, y_kora, 0.0)
	parent.add_child(root)

	var k := Kit.new()
	var prayer_wheel_cnt := 0

	# 1. Stepped Podium & 4 Grand Ceremonial Stairways (local y = 0 is Kora Square, y = PODIUM_H is temple floor)
	prayer_wheel_cnt += _build_podium_and_stairs(k)

	# 2. Exterior Temple Mountain Tiers, Porticos, 8 Spoke Banners, Corner Pavilions, Drum & Golden Crown
	_build_exterior_temple(k)

	# 3. Walkable Grand Prismatic Council Chamber Interior (Floor Wheel, 8 Prismarch Alcoves, 9th Empty Sultan Seat,
	#    Piers, Ambulatory, Upper Scribes' Gallery, Stained-Glass Drum & Volumetric Prismatic Shafts)
	_build_council_chamber(k)

	var sb := Parts.make_body(root, "TempleCol")
	var st := k.build(root, mats, sb, 1)
	# Force DOUBLE-SIDED shadow casting on all solid architectural shells in RainbowTemple so directional sun & moonlight
	# NEVER punch through single-sided ceilings/roofs into the Council Chamber (`05`, `06`)!
	for ch in root.get_children():
		if ch is MeshInstance3D:
			var mi := ch as MeshInstance3D
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

	# 4. Four Rotating Monumental Sanctuary Prayer Wheels in the diagonal ambulatory alcoves (NE, SE, SW, NW)
	for di in range(4):
		var ang := float(di) * PI * 0.5 + PI * 0.25
		var wpos := Vector3(sin(ang) * 19.3, PODIUM_H, -cos(ang) * 19.3)
		var piv := Parts.make_rotating_great_wheel(root, mats, sb, "SanctuaryWheel_%d" % di, wpos, 1.08, 3.0)
		wheels_out.append({"node": piv, "speed": 0.22 if di % 2 == 0 else -0.22})
		prayer_wheel_cnt += 1

	# 5. Architectural Lighting (Interior Council Chamber + Exterior Monumental Night Uplighting)
	_build_lights(root, lights_out)

	return {
		"tris": int(st["tris"]),
		"prayer_wheels": prayer_wheel_cnt,
		"floor_y": y_kora + PODIUM_H,
		"prismarch_seats": 8,
		"sultan_seat": true,
		"walk_probes": [
			Vector3(4.5, y_kora + PODIUM_H, 0.0),          # Open Broken Wheel ring beside central Prismatic Altar
			Vector3(0.0, y_kora + PODIUM_H, 24.5),         # South Portico threshold
			Vector3(0.0, y_kora + PODIUM_H + 1.35, -14.2), # Sultan's Elevated Empty Dais
			Vector3(19.5, y_kora + PODIUM_H, 0.0),         # East Ambulatory
			Vector3(0.0, y_kora + PODIUM_H, 10.5),         # Council floor south axis
		],
	}


static func _build_podium_and_stairs(k: Kit) -> int:
	var pw_cnt := 0
	var p_base := _chamfer_sq(PODIUM_HALF + 0.65, 6.2)
	var p_top := _chamfer_sq(PODIUM_HALF, 6.0)
	# Solid battered ashlar podium descending 1.5 m below Kora floor so zero gaps ever show
	k.taper("qb.ashlar", p_base, -1.5, p_top, PODIUM_H - 0.16, {"top": false})
	# Crisp protruding cornice molding + dark basalt dado stripe
	k.taper("qb.plinth", _chamfer_sq(PODIUM_HALF + 0.35, 6.1), PODIUM_H - 0.34, _chamfer_sq(PODIUM_HALF + 0.35, 6.1), PODIUM_H, {"top": false})
	k.taper("qb.band", _chamfer_sq(PODIUM_HALF + 0.16, 6.0), PODIUM_H - 0.74, _chamfer_sq(PODIUM_HALF + 0.16, 6.0), PODIUM_H - 0.34, {"top": false})
	# Walkable outer podium terrace deck ring (leave central R < 17.5 m for the Council Chamber's inlaid marble floor!)
	k.flat("qb.kora.floor", p_top, PODIUM_H, true)
	k.sol_floor(p_top, PODIUM_H, 1.8)

	# Perimeter low carved stone balustrades around podium terrace (gapped cleanly at the 4 cardinal 11 m stair heads!)
	var ph := PODIUM_H
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		# Stairway descends toward +Z (from z = PODIUM_HALF out to PODIUM_HALF + STAIR_RUN)
		# SnKit stair climbs toward -Z, so start at z0 = PODIUM_HALF + STAIR_RUN and climb toward -Z!
		k.stair("qb.ashlar", 0.0, 0.0, PODIUM_HALF + STAIR_RUN, 10.2, PODIUM_H / 22.0, STAIR_RUN / 22.0, 22, {"nose": "qb.gilt.m", "to_edge": false})
		# Flanking stepped stone cheek walls with gilt prayer-wheel balustrades
		for sx: float in [-1.0, 1.0]:
			var cx := sx * 5.65
			# Stepped ashlar cheek walls capped with crisp beveled dark-stone & gilded coping plates (`34`!)
			k.bx("qb.ashlar", cx - 0.60, -0.4, PODIUM_HALF - 0.2, cx + 0.60, ph + 0.96, PODIUM_HALF + 1.8, 0.03)
			k.bx("qb.plinth", cx - 0.68, ph + 0.96, PODIUM_HALF - 0.26, cx + 0.68, ph + 1.08, PODIUM_HALF + 1.88, 0.02)
			k.bx("qb.ashlar", cx - 0.55, -0.4, PODIUM_HALF + 1.8, cx + 0.55, ph * 0.66 + 0.90, PODIUM_HALF + 4.8, 0.03)
			k.bx("qb.plinth", cx - 0.63, ph * 0.66 + 0.90, PODIUM_HALF + 1.76, cx + 0.63, ph * 0.66 + 1.02, PODIUM_HALF + 4.86, 0.02)
			k.bx("qb.ashlar", cx - 0.55, -0.4, PODIUM_HALF + 4.8, cx + 0.55, ph * 0.34 + 0.85, PODIUM_HALF + STAIR_RUN + 0.8, 0.03)
			k.bx("qb.plinth", cx - 0.63, ph * 0.34 + 0.85, PODIUM_HALF + 4.76, cx + 0.63, ph * 0.34 + 0.97, PODIUM_HALF + STAIR_RUN + 0.88, 0.02)
			k.bx("qb.gilt.m", cx - 0.65, ph * 0.34 + 0.96, PODIUM_HALF + 4.78, cx + 0.65, ph * 0.34 + 1.02, PODIUM_HALF + STAIR_RUN + 0.86, 0.01)
			k.sol_box(cx - 0.60, 0.0, PODIUM_HALF - 0.2, cx + 0.60, ph + 1.05, PODIUM_HALF + STAIR_RUN + 0.8)
			# Newel bronze lamp standards at foot and head of stairs
			Parts.electric_lamp_post(k, Vector3(cx, ph + 1.05, PODIUM_HALF + 0.6), 0.0, 3.2, false)
			Parts.incense_brazier(k, Vector3(sx * 7.2, 0.0, PODIUM_HALF + STAIR_RUN + 1.6), 1.15)
			# Terrace parapet runs left & right of the stair head + hand prayer-wheel banks facing outward
			var x_in := 6.3
			var x_out := PODIUM_HALF - 6.2
			var mid_x := sx * (x_in + x_out) * 0.5
			var run_w := x_out - x_in
			k.bx("qb.ashlar", minf(sx * x_in, sx * x_out), ph, PODIUM_HALF - 0.65, maxf(sx * x_in, sx * x_out), ph + 0.92, PODIUM_HALF - 0.05, 0.02)
			k.bx("qb.gilt.m", minf(sx * x_in, sx * x_out), ph + 0.92, PODIUM_HALF - 0.70, maxf(sx * x_in, sx * x_out), ph + 1.02, PODIUM_HALF, 0.01)
			k.sol_box(minf(sx * x_in, sx * x_out), ph, PODIUM_HALF - 0.65, maxf(sx * x_in, sx * x_out), ph + 1.05, PODIUM_HALF)
			pw_cnt += Parts.prayer_wheel_bank(k, Vector3(mid_x, ph, PODIUM_HALF - 1.1), PI, run_w - 0.8, 10, 0.20, 0.66)
		# Diagonal corner chorten perched cleanly on a broad centered terrace plinth (clear of the wall corner!)
		k.prism("qb.ashlar", Parts.reg_poly(8, 2.35, PI / 8.0, Vector2(PODIUM_HALF - 5.1, PODIUM_HALF - 5.1)), ph, ph + 0.34)
		Parts.chorten(k, Vector3(PODIUM_HALF - 5.1, ph + 0.34, PODIUM_HALF - 5.1), 0.72)
		k.pop()
	return pw_cnt


static func _build_exterior_temple(k: Kit) -> void:
	var fy := PODIUM_H
	var t1_h := 9.20    # Lower white battered sanctum wall height
	var t2_y0 := fy + t1_h
	var t2_h := 5.40    # Upper cinnabar-red clerestory tier (ends at DRUM_Y0 = 14.60)

	# --- TIER 1: Walkable Hollow Outer Octagonal-Square Shell (R = 21.8..23.2 m) with 4 Grand Porticos ---
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		# Main cardinal outer facade wall at z = +21.8..+23.0 (thickness 1.2 m), leaving central 5.6 m x 6.4 m open doorway!
		var wall_a := Vector2(-15.5, 22.0)
		var wall_b := Vector2(15.5, 22.0)
		var portal_ops := [{"s": 15.5, "w": 5.8, "h": 6.4, "y": fy, "head": "step", "n": 4, "rise": 1.2, "nosill": true}]
		# Exterior face (facing +Z outward), richly carved warm yeseria interior wall with crimson-gold dado
		k.wall("qb.wash", wall_a, wall_b, 1.2, fy, fy + t1_h, portal_ops, {
			"at": Vector2(0.0, 50.0), "orders": 2, "od": 0.22, "os": 0.26, "revkey": "qb.lacq.r", "back": true, "backkey": "qb.yeseria",
		})
		# Articulated interior ambulatory wall: carved crimson wainscoting, gilded dado rail & rhythmic dark-timber vertical bay pilasters breaking up the beige wallpaper (`07`, `33`)!
		k.bx("qb.marble.k", -15.4, fy, 20.64, -3.3, fy + 0.36, 20.82, 0.01)
		k.bx("qb.marble.k", 3.3, fy, 20.64, 15.4, fy + 0.36, 20.82, 0.01)
		k.bx("qb.redwall", -15.2, fy + 0.36, 20.68, -3.4, fy + 2.55, 20.80, 0.01)
		k.bx("qb.redwall", 3.4, fy + 0.36, 20.68, 15.2, fy + 2.55, 20.80, 0.01)
		k.bx("qb.gilt.m", -15.2, fy + 2.52, 20.64, -3.4, fy + 2.68, 20.80, 0.01)
		k.bx("qb.gilt.m", 3.4, fy + 2.52, 20.64, 15.2, fy + 2.68, 20.80, 0.01)
		for pil_in: float in [-13.0, -9.2, -5.4, 5.4, 9.2, 13.0]:
			k.bx("qb.timber.r", pil_in - 0.16, fy + 0.34, 20.60, pil_in + 0.16, fy + 7.20, 20.82, 0.01)
			k.bx("qb.gilt.m", pil_in - 0.22, fy + 6.95, 20.56, pil_in + 0.22, fy + 7.22, 20.82, 0.01)
		# Polychrome haft-rangi tile spandrel band + rhythmic stone corner quoins, stepped battered pilasters & timber rafter brackets!
		k.bx("qb.ashlar", -15.6, fy, 21.95, 15.6, fy + 1.15, 22.24, 0.02)
		for px_t: float in [-15.3, -7.8, 7.8, 15.3]:
			k.taper("qb.ashlar", Parts.rect2(px_t - 0.56, 21.92, px_t + 0.56, 22.34), fy,
				Parts.rect2(px_t - 0.42, 21.92, px_t + 0.42, 22.22), fy + t1_h - 0.50, {"top": true})
		for r_bx: float in [-14.2, -11.5, -8.8, 8.8, 11.5, 14.2]:
			k.bx("qb.timber", r_bx - 0.14, fy + t1_h - 0.92, 22.02, r_bx + 0.14, fy + t1_h - 0.52, 22.52, 0.01)
		k.bx("qb.haft", -15.5, fy + t1_h - 1.55, 22.02, 15.5, fy + t1_h - 0.55, 22.16, 0.01)
		k.bx("qb.band", -15.7, fy + t1_h - 0.55, 21.95, 15.7, fy + t1_h + 0.02, 22.34, 0.02)
		k.bx("qb.gilt.m", -15.8, fy + t1_h + 0.02, 21.95, 15.8, fy + t1_h + 0.18, 22.42, 0.01)
		for wx: float in [-13.2, -9.8, 9.8, 13.2]:
			Parts.tibetan_window(k, Vector3(wx, fy + 1.85, 22.02), 0.0, 1.15, 1.65, "qb.ochre", "qb.win")
			Parts.tibetan_window(k, Vector3(wx, fy + 5.25, 22.02), 0.0, 1.15, 1.55, "qb.ochre", "qb.win")

		# Grand Double-Height Processional Portico (z = +22.0 .. +26.4, w = 12.6 m)
		for cx: float in [-5.6, -2.9, 2.9, 5.6]:
			Parts.bracket_column(k, Vector3(cx, fy, 25.8), 6.8, 0.0, "qb.lacq.r", "qb.gilt", 0.30, true)
		# Portico architrave beam, coffered soffit, gilt frieze, and Xanadui script lintel plaque!
		k.bx("qb.timber.r", -6.4, fy + 6.8, 22.0, 6.4, fy + 7.45, 26.4, 0.03)
		k.flat("qb.coffer", Parts.rect2(-6.0, 22.1, 6.0, 25.9), fy + 6.79, false)
		k.bx("qb.band", -6.55, fy + 7.45, 22.0, 6.55, fy + 8.05, 26.55, 0.02)
		# Canonical Xanadui script lintel ("Ḍikrī." on South/North, "Qiblai." on East/West)
		var scr_key := "qb.scr.hall" if (side_i % 2 == 0) else "qb.scr.gate"
		k.panel(scr_key, Vector3(-2.6, fy + 6.88, 26.58), Vector3(2.6, fy + 6.88, 26.58), Vector3(2.6, fy + 7.98, 26.58), Vector3(-2.6, fy + 7.98, 26.58), Vector3.BACK)
		# Portico hipped golden canopy roof + Wheel-and-Deer gilt finial
		var roof_top := Parts.gilt_hip_roof(k, 0.0, fy + 8.05, 24.2, 12.6, 4.4, 2.4, "qb.roof.gilt", 0.85)
		Parts.wheel_finial(k, Vector3(0.0, roof_top, 25.6), 0.0, 1.05)
		# Portico hanging electrified lanterns
		for lx: float in [-4.2, 0.0, 4.2]:
			Parts.hanging_lantern(k, Vector3(lx, fy + 6.78, 24.3), 1.15, 1.15, "qb.lamp")

		# Diagonal corner bastion walls closing the outer octagonal shell (articulated richly — ZERO blank white plaster slab in `03`/`04`!)
		var da := Vector2(15.5, 22.0)
		var db := Vector2(22.0, 15.5)
		k.wall("qb.wash", da, db, 1.2, fy, fy + t1_h, [], {"at": Vector2(40.0, 40.0), "back": true, "backkey": "qb.yeseria"})
		var dmid := (da + db) * 0.5
		var dlen := da.distance_to(db)
		k.push(k.at(Vector3(dmid.x, fy, dmid.y), PI * 0.25))
		# Ashlar base dado, corner pilasters, upper haft-rangi tile spandrel frieze, maroon twig band, gilt trim & timber rafters!
		k.bx("qb.ashlar", -dlen * 0.52, 0.0, -0.04, dlen * 0.52, 1.18, 0.24, 0.02)
		k.bx("qb.haft", -dlen * 0.50, t1_h - 1.55, -0.02, dlen * 0.50, t1_h - 0.55, 0.16, 0.01)
		k.bx("qb.band", -dlen * 0.52, t1_h - 0.55, -0.04, dlen * 0.52, t1_h + 0.02, 0.34, 0.02)
		k.bx("qb.gilt.m", -dlen * 0.53, t1_h + 0.02, -0.04, dlen * 0.53, t1_h + 0.18, 0.42, 0.01)
		for dp_x: float in [-dlen * 0.42, 0.0, dlen * 0.42]:
			k.taper("qb.ashlar", Parts.rect2(dp_x - 0.36, -0.04, dp_x + 0.36, 0.30), 0.0, Parts.rect2(dp_x - 0.26, -0.04, dp_x + 0.26, 0.20), t1_h - 0.52, {"top": true})
		for dr_x: float in [-3.4, -1.7, 1.7, 3.4]:
			k.bx("qb.timber", dr_x - 0.12, t1_h - 0.92, 0.0, dr_x + 0.12, t1_h - 0.52, 0.48, 0.01)
		# Symmetrical 2x2 pair of recessed Tibetan windows breaking up the diagonal wall rhythmically!
		for dwx: float in [-2.1, 2.1]:
			Parts.tibetan_window(k, Vector3(dwx, 1.85, 0.04), 0.0, 1.10, 1.60, "qb.ochre", "qb.win")
			Parts.tibetan_window(k, Vector3(dwx, 5.25, 0.04), 0.0, 1.10, 1.50, "qb.ochre", "qb.win")
		k.pop()
		k.pop()

	# Tier 1 SOLID DOUBLE-FACED Roof Slab (thick closed masonry roof sealing ambulatory airtight against sun & moonlight!)
	var outer_t1 := _chamfer_sq(22.4, 6.6)
	var inner_t2 := _chamfer_sq(16.4, 4.7)
	k.band("qb.plinth", outer_t1, inner_t2, t2_y0 + 0.06, true)
	k.band("qb.plinth", outer_t1, inner_t2, t2_y0 - 0.36, false)
	k.band("qb.coffer", outer_t1, _oct_poly(CHAMBER_R + 0.3), t2_y0 - 0.16, false)  # Ceiling of outer ambulatory!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			# Pulled flush onto solid Tier 1 chamfered roof deck (16.0+2.0=18.0 -> x+z=36.0 < 37.5 chamfer line!)
			var px := sx * 15.9
			var pz := sz * 15.9
			# Stepped corbeled stone corner buttress beneath the pavilion along the outer diagonal wall
			k.bx("qb.ashlar", px - 2.15, t2_y0 - 1.35, pz - 2.15, px + 2.15, t2_y0, pz + 2.15, 0.04)
			k.bx("qb.plinth", px - 2.35, t2_y0 - 0.45, pz - 2.35, px + 2.35, t2_y0 + 0.12, pz + 2.35, 0.03)
			# Corner roof turret base + sturdy fluted stone-and-lacquer columned pavilion with carved balustrade & gilt brackets!
			k.bx("qb.redwall", px - 2.05, t2_y0, pz - 2.05, px + 2.05, t2_y0 + 1.25, pz + 2.05, 0.04)
			k.bx("qb.gilt.m", px - 2.14, t2_y0 + 1.18, pz - 2.14, px + 2.14, t2_y0 + 1.32, pz + 2.14, 0.01)
			for cx: float in [-1.50, 1.50]:
				for cz: float in [-1.50, 1.50]:
					Parts.bracket_column(k, Vector3(px + cx, t2_y0 + 1.30, pz + cz), 3.35, 0.0, "qb.lacq.r", "qb.gilt", 0.24, false)
			k.bx("qb.timber.r", px - 1.92, t2_y0 + 4.35, pz - 1.92, px + 1.92, t2_y0 + 4.68, pz + 1.92, 0.02)
			var ptop := Parts.gilt_hip_roof(k, px, t2_y0 + 4.65, pz, 4.3, 4.3, 2.45, "qb.roof.gilt", 0.88)
			k.ball("qb.gilt", Vector3(px, ptop + 0.42, pz), 0.32, 12, 1.4)

	# --- ALL 8 ORDER BANNERS ON THE RAINBOW TEMPLE (each turned strictly toward its own spoke!) ---
	# Spoke i direction: dx = sin(i*45°), dz = -cos(i*45°), yaw facing spoke = atan2(dx, dz)
	for sp in range(8):
		var a := float(sp) * PI * 0.25
		var dx := sin(a)
		var dz := -cos(a)
		var b_yaw := atan2(dx, dz)
		var is_diag := (sp % 2 == 1)
		var rad := 22.8 if is_diag else 20.6
		var side_off := 0.0 if is_diag else 7.6
		var bx := dx * rad - dz * side_off
		var bz := dz * rad + dx * side_off
		Parts.spoke_banner(k, Vector3(bx, t2_y0, bz), b_yaw, sp, 13.5, 2.5)

	# --- TIER 2: Cinnabar-Red Clerestory Upper Mass (t2_y0 .. fy + DRUM_Y0, octagonal-square 33 x 33 m) ---
	var t2_top := fy + DRUM_Y0
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		# Battered cinnabar wall segments (exterior facing +Z)
		k.taper("qb.redwall", Parts.rect2(-12.2, 15.6, 12.2, 16.8), t2_y0, Parts.rect2(-11.8, 15.4, 11.8, 16.5), t2_top, {"top": true})
		# Diagonal wall connecting to adjacent cardinal
		var da := Vector2(11.8, 16.5)
		var db := Vector2(16.5, 11.8)
		k.wall("qb.redwall", da, db, 1.1, t2_y0, t2_top, [], {"at": Vector2(40.0, 40.0), "back": true, "backkey": "qb.redwall"})
		# Polychrome zellige cornice + maroon twig band + gold crown trim
		k.bx("qb.zellige", -12.1, t2_top - 1.35, 16.46, 12.1, t2_top - 0.50, 16.64, 0.01)
		k.bx("qb.band", -12.25, t2_top - 0.50, 16.40, 12.25, t2_top + 0.04, 16.74, 0.02)
		k.bx("qb.gilt", -12.35, t2_top + 0.04, 16.40, 12.35, t2_top + 0.22, 16.80, 0.01)
		# Rhythmic row of clerestory Tibetan windows
		for wx: float in [-8.4, -4.2, 0.0, 4.2, 8.4]:
			Parts.tibetan_window(k, Vector3(wx, t2_y0 + 1.55, 16.62), 0.0, 1.10, 1.65, "qb.gilt.m", "qb.win")
		# Gilded Wheel-and-Deer parapet emblem on each cardinal face
		Parts.wheel_finial(k, Vector3(0.0, t2_top + 0.22, 16.3), 0.0, 1.18)
		k.pop()
	# Tier 2 SOLID THICK ROOF SLAB sealing airtight ABOVE the ornate `qb.coffer` lotus ceiling (`t2_top - 0.08`)!
	k.band("qb.plinth", _chamfer_sq(16.8, 4.8), _oct_poly(DRUM_R - 0.05, PI / 8.0), t2_top + 0.24, true)
	k.band("qb.plinth", _chamfer_sq(16.8, 4.8), _oct_poly(DRUM_R - 0.05, PI / 8.0), t2_top + 0.04, false)
	k.taper("qb.ashlar", _oct_poly(DRUM_R + 0.95, PI / 8.0), t2_top + 0.04, _oct_poly(DRUM_R + 0.95, PI / 8.0), t2_top + 0.26, {"top": false, "bot": false})

	# --- TIER 3: THE EIGHT-BAND PRISMATIC STAINED-GLASS LANTERN DRUM (fy + DRUM_Y0 .. fy + DRUM_Y1) ---
	var d0 := fy + DRUM_Y0
	var d1 := fy + DRUM_Y1
	var r_in := DRUM_R
	var r_out := DRUM_R + 0.95
	var oct_in := _oct_poly(r_in, PI / 8.0)
	var oct_out := _oct_poly(r_out, PI / 8.0)

	# 8 Octagonal facets: each aligned to Spoke 0..7!
	# Note: reg_poly starts at angle PI/8 (+x,+z); compute facet mid-angle and map to canonical Order index (0=N -Z, clockwise)
	for fi in range(8):
		var p0 := oct_out[fi]
		var p1 := oct_out[(fi + 1) % 8]
		var mid := (p0 + p1) * 0.5
		var bearing := fposmod(atan2(mid.x, -mid.y) + TAU, TAU)
		var ord_idx := int(round(bearing / (PI * 0.25))) % 8
		var oid: String = str(QbMats.ORDERS[ord_idx]["id"])
		var face_len := p0.distance_to(p1)
		var ops := [{
			"s": face_len * 0.5, "w": face_len * 0.64, "h": (d1 - d0) - 1.5, "y": d0 + 0.75,
			"head": "lancet", "n": 14, "rise": 1.45, "fill": "st." + oid, "fill_d": 0.48, "metres": true, "shut": true,
		}]
		# Outer stone-and-gilt face of lantern drum
		k.wall("qb.ashlar", p0, p1, 0.95, d0, d1, ops, {
			"at": mid * 4.0, "orders": 1, "od": 0.24, "os": 0.20, "revkey": "qb.gilt.m", "back": true, "backkey": "qb.wash.in", "solid": false,
		})
		# Mullion ribs & exterior gilded corner pilasters on the drum
		var fdir := (p1 - p0).normalized()
		var fnrm := Vector2(fdir.y, -fdir.x)
		if fnrm.dot(mid) < 0.0:
			fnrm = -fnrm
		var fyaw := atan2(fnrm.x, fnrm.y)
		k.push(k.at(Vector3(p0.x, d0, p0.y), fyaw))
		k.bx("qb.gilt.m", -0.32, 0.0, -0.32, 0.32, d1 - d0 + 0.3, 0.32, 0.03)
		k.pop()
		# Authentic Himalayan/Persian octagonal lotus & chevron girih tracery in dark patinated bronze (ZERO perpendicular Christian Cross in `05`/`06`!)
		k.push(k.at(Vector3(mid.x, d0 + 0.7, mid.y), fyaw))
		var win_h := (d1 - d0) - 1.6
		var win_hw := face_len * 0.30
		var r_rose := minf(win_hw * 0.56, win_h * 0.24)
		var rose_y := win_h * 0.54
		# Circular bronze rose-medallion ring + diagonal X-chevron girih ribs (strictly non-cruciform!)
		for rj in range(16):
			var ra0 := TAU * float(rj) / 16.0
			var ra1 := TAU * float(rj + 1) / 16.0
			var rp0 := Vector3(cos(ra0) * r_rose, rose_y + sin(ra0) * r_rose, -0.46)
			var rp1 := Vector3(cos(ra1) * r_rose, rose_y + sin(ra1) * r_rose, -0.46)
			k.tube("qb.bronze", PackedVector3Array([rp0, rp1]), 0.052, 6, false)
		for sx_g: float in [-1.0, 1.0]:
			k.tube("qb.bronze", PackedVector3Array([
				Vector3(sx_g * win_hw, 0.08, -0.46),
				Vector3(sx_g * r_rose * 0.72, rose_y - r_rose * 0.72, -0.46),
			]), 0.048, 6, false)
			k.tube("qb.bronze", PackedVector3Array([
				Vector3(sx_g * win_hw, win_h * 0.76, -0.46),
				Vector3(sx_g * r_rose * 0.72, rose_y + r_rose * 0.72, -0.46),
			]), 0.048, 6, false)
		k.pop()

	# --- TIER 4: GOLDEN CROWN EAVES, LOTUS DOME & EIGHT-SPOKED WHEEL SPIRE (d1 .. fy + 32.5 m) ---
	# Hollow sweeping octagonal golden pagoda eave collar around top of lantern drum (open interior for vaulted dome!)
	k.taper("qb.roof.gilt", _oct_poly(r_out + 2.4, PI / 8.0), d1 - 0.15, _oct_poly(r_out - 0.4, PI / 8.0), d1 + 1.85, {"top": false, "bot": false})
	k.band("qb.timber.r", _oct_poly(r_out + 2.35, PI / 8.0), _oct_poly(r_in - 0.05, PI / 8.0), d1 - 0.18, false)
	k.taper("qb.timber.r", _oct_poly(r_out + 2.1, PI / 8.0), d1 - 0.38, _oct_poly(r_out + 2.35, PI / 8.0), d1 - 0.14, {"top": false, "bot": false})
	# Upper golden lotus dome with 24 smooth facets + 8 prominent raised golden exterior meridian ribs
	var dome_y0 := d1 + 1.75
	var dome_prof := PackedVector2Array([
		Vector2(r_out - 0.8, dome_y0),
		Vector2(r_out - 0.3, dome_y0 + 1.5),
		Vector2(r_out * 0.84, dome_y0 + 3.6),
		Vector2(r_out * 0.56, dome_y0 + 5.6),
		Vector2(r_out * 0.24, dome_y0 + 6.9),
		Vector2(0.8, dome_y0 + 7.4),
	])
	k.lathe("qb.roof.gilt", dome_prof, 24)
	# Gilt finial lantern + towering Golden Eight-Spoked Wheel crowning the entire city!
	var fin_y := dome_y0 + 7.35
	var spire_prof := PackedVector2Array([
		Vector2(1.4, fin_y), Vector2(1.1, fin_y + 0.8),
		Vector2(0.55, fin_y + 2.2), Vector2(0.22, fin_y + 3.4), Vector2(0.0, fin_y + 3.6),
	])
	k.lathe("qb.gilt", spire_prof, 16)
	Parts.wheel_finial(k, Vector3(0.0, fin_y + 3.1, 0.0), 0.0, 1.55)
	Parts.wheel_finial(k, Vector3(0.0, fin_y + 3.1, 0.0), PI * 0.5, 1.55)


static func _build_council_chamber(k: Kit) -> void:
	var fy := PODIUM_H

	# --- 1. MONUMENTAL EIGHT-SPOKED BROKEN WHEEL FLOOR (flush inlaid marble, dark basalt & gilt brass) ---
	var floor_oct := _oct_poly(CHAMBER_R + 1.6, PI / 8.0)
	k.flat("qb.temple.floor", floor_oct, fy + 0.018, true)
	# Cream Calacatta outer border ring
	k.band("qb.marble.w", _oct_poly(CHAMBER_R + 1.4, PI / 8.0), _oct_poly(CHAMBER_R - 0.9, PI / 8.0), fy + 0.026, true)
	# Two concentric inlaid brass circumambulation rings (r = 3.2, 7.4, 12.2 m)
	for ring_r: float in [3.2, 7.4, 12.2]:
		k.band("qb.gilt", Parts.reg_poly(48, ring_r + 0.16), Parts.reg_poly(48, ring_r - 0.16), fy + 0.040, true)
	# Central Hub Medallion + Sacred Gilded Reliquary Crown & Jeweled Collar Rings enveloping the Meshy Prismatic Crystal Column (`05`, `06`, `33`)!
	k.flat("qb.marble.w", Parts.reg_poly(32, 3.06), fy + 0.028, true)
	k.band("qb.marble.k", Parts.reg_poly(32, 2.55), Parts.reg_poly(32, 1.85), fy + 0.036, true)
	k.flat("m.bl", Parts.reg_poly(24, 1.85), fy + 0.038, true)
	k.band("qb.gilt", Parts.reg_poly(24, 1.94), Parts.reg_poly(24, 1.72), fy + 0.044, true)
	k.flat("qb.gilt", Parts.reg_poly(16, 0.72), fy + 0.048, true)
	# Ornate cast-bronze & turquoise reliquary cage, engraved vertical gold clasps & crowning Eight-Spoked Broken Wheel atop the crystal pillar (`y = 1.18..3.35 m`)!
	var ay0 := fy + 0.048
	for ry_c: float in [1.26, 1.68, 2.12]:
		k.band("qb.gilt", Parts.reg_poly(16, 0.415), Parts.reg_poly(16, 0.345), ay0 + ry_c, true)
		k.prism("qb.bronze", Parts.reg_poly(16, 0.405), ay0 + ry_c - 0.045, ay0 + ry_c + 0.045, {"smooth": true})
		for ji in range(8):
			var ja := float(ji) * PI * 0.25
			k.ball("qb.ceramic.tq" if ji % 2 == 0 else "w.cr", Vector3(cos(ja) * 0.41, ay0 + ry_c, sin(ja) * 0.41), 0.042, 8)
	for ri_v in range(4):
		var va := float(ri_v) * PI * 0.5 + PI * 0.25
		k.push(k.at(Vector3(cos(va) * 0.375, ay0 + 1.24, sin(va) * 0.375), atan2(cos(va), sin(va))))
		k.bx("qb.gilt", -0.048, 0.0, -0.035, 0.048, 1.06, 0.035, 0.01)
		k.pop()
	# Flared gilded double-lotus reliquary capital crowning the crystal summit + sleek flankerless Eight-Spoked Broken Wheel centerpiece!
	k.lathe("qb.gilt", PackedVector2Array([
		Vector2(0.36, ay0 + 2.22), Vector2(0.52, ay0 + 2.34), Vector2(0.58, ay0 + 2.44), Vector2(0.42, ay0 + 2.52), Vector2(0.24, ay0 + 2.56),
	]), 16)
	Parts.wheel_finial(k, Vector3(0.0, ay0 + 2.50, 0.0), 0.0, 0.64, "qb.gilt", false)

	# 8 Radial Polychrome Spokes radiating from Hub (r=3.2) to Chamber perimeter (r=15.4) in each Order's marble!
	for sp in range(8):
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		var ang := float(sp) * PI * 0.25
		var dx := sin(ang)
		var dz := -cos(ang)
		var yaw := atan2(dx, dz)
		k.push(k.at(Vector3.ZERO, yaw))
		# Colored marble inlay band + twin thin gilt-brass edge strips
		k.quad("m." + oid, Vector3(-0.48, fy + 0.030, 3.2), Vector3(0.48, fy + 0.030, 3.2), Vector3(0.48, fy + 0.030, 15.2), Vector3(-0.48, fy + 0.030, 15.2), Vector3.UP)
		for sx: float in [-1.0, 1.0]:
			k.quad("qb.gilt", Vector3(sx * 0.48 - 0.045, fy + 0.036, 3.2), Vector3(sx * 0.48 + 0.045, fy + 0.036, 3.2), Vector3(sx * 0.48 + 0.045, fy + 0.036, 15.2), Vector3(sx * 0.48 - 0.045, fy + 0.036, 15.2), Vector3.UP)
		k.pop()

	# --- 2. 8 MONUMENTAL STRUCTURAL PIERS & COMPRESSION RIBS ---
	var pier_r := CHAMBER_R
	for pi_i in range(8):
		var a := PI / 8.0 + float(pi_i) * PI * 0.25
		var px := cos(a) * pier_r
		var pz := sin(a) * pier_r
		var pyaw := atan2(-px, -pz)
		k.push(k.at(Vector3(px, fy, pz), pyaw))
		# Stepped marble & basalt base
		k.bx("qb.marble.k", -1.25, 0.0, -1.25, 1.25, 0.65, 1.25, 0.04)
		k.bx("qb.marble.w", -1.05, 0.65, -1.05, 1.05, 1.25, 1.05, 0.03)
		# Compound lacquered red & carved stone shaft rising to +14.6 m
		k.bx("qb.ashlar", -0.90, 1.25, -0.90, 0.90, DRUM_Y0, 0.90, 0.03)
		for sx: float in [-0.76, 0.76]:
			for sz: float in [-0.76, 0.76]:
				k.prism("qb.lacq.r", Parts.reg_poly(10, 0.25, 0.0, Vector2(sx, sz)), 1.25, DRUM_Y0 - 0.5, {"smooth": true})
			k.bx("qb.gilt.m", sx - 0.14, 1.25, 0.78, sx + 0.14, DRUM_Y0 - 0.4, 0.98, 0.02)
		# Stepped sculpted timber-and-gilt bracket corbel arch rib springing cleanly from pier capital to lantern drum (replaces bent pipe!)
		k.bx("qb.gilt", -1.18, DRUM_Y0 - 0.65, -1.18, 1.18, DRUM_Y0, 1.18, 0.03)
		var rib_span := pier_r - DRUM_R + 0.2
		for rseg in range(4):
			var f0 := float(rseg) / 4.0
			var f1 := float(rseg + 1) / 4.0
			var z0 := 0.82 + f0 * (rib_span - 0.6)
			var z1 := 0.82 + f1 * (rib_span - 0.6)
			var y_lo := DRUM_Y0 - 1.35 + f0 * 1.18
			var y_hi := DRUM_Y0 - 0.08
			k.bx("qb.timber.r", -0.34, y_lo, z0, 0.34, y_hi, z1, 0.02)
			k.bx("qb.gilt.m", -0.40, y_lo - 0.12, z0 - 0.02, 0.40, y_lo + 0.06, z1 + 0.02, 0.01)
		# Wall-mounted electrified bronze sanctuary torchere lantern facing inward
		Parts.hanging_lantern(k, Vector3(0.0, 5.8, 1.65), 0.75, 1.05, "qb.lamp.in")
		k.bx("qb.bronze", -0.06, 5.75, 0.85, 0.06, 5.90, 1.72, 0.01)
		k.sol_box(-1.25, 0.0, -1.25, 1.25, 6.0, 1.25)
		k.pop()

	# Airtight Coffered Octagonal Ceiling Ring + Molded Timber-and-Gilt Octagonal Drum Cornice (eliminates jagged ceiling cut in `05`/`06`!)
	k.band("qb.coffer", _oct_poly(CHAMBER_R + 1.35, PI / 8.0), _oct_poly(DRUM_R - 0.14, PI / 8.0), fy + DRUM_Y0 - 0.08, false)
	k.band("qb.ashlar", _oct_poly(CHAMBER_R + 1.55, PI / 8.0), _oct_poly(DRUM_R - 0.14, PI / 8.0), fy + DRUM_Y0 + 0.32, true)
	k.band("qb.timber.r", _oct_poly(DRUM_R + 0.95, PI / 8.0), _oct_poly(DRUM_R - 0.24, PI / 8.0), fy + DRUM_Y0 - 0.14, false)
	k.band("qb.gilt", _oct_poly(DRUM_R + 0.56, PI / 8.0), _oct_poly(DRUM_R - 0.26, PI / 8.0), fy + DRUM_Y0 - 0.24, false)
	k.taper("qb.timber.r", _oct_poly(DRUM_R + 0.92, PI / 8.0), fy + DRUM_Y0 - 0.42, _oct_poly(DRUM_R + 0.92, PI / 8.0), fy + DRUM_Y0 - 0.06, {"top": false, "bot": false, "in": true})
	# Continuous airtight carved crimson-and-gold inner octagonal clerestory drum with 3-bay gilded Decree panels (ZERO blank flat red slabs!)
	var cl_oct := _oct_poly(CHAMBER_R + 0.65, PI / 8.0)
	for ci in range(8):
		var c0 := cl_oct[ci]
		var c1 := cl_oct[(ci + 1) % 8]
		var cmid := (c0 + c1) * 0.5
		k.wall("qb.redwall", c0, c1, 1.15, fy + GAL_Y - 0.15, fy + DRUM_Y0 + 1.10, [], {"at": cmid * 3.0, "back": true, "backkey": "qb.redwall", "solid": false})
		var cdir := (c1 - c0).normalized()
		var cnrm := Vector2(cdir.y, -cdir.x)
		if cnrm.dot(-cmid) < 0.0:
			cnrm = -cnrm
		var cyaw := atan2(cnrm.x, cnrm.y)
		var clen := c0.distance_to(c1)
		var inner_face := cmid + cnrm * 1.05
		k.push(k.at(Vector3(inner_face.x, fy + DRUM_Y0 - 0.36, inner_face.y), cyaw))
		# Deep matte carved timber cove & zellige frieze sealing the wall-to-ceiling seam!
		k.bx("qb.timber.r", -clen * 0.48, 0.0, -0.10, clen * 0.48, 0.38, 0.38, 0.02)
		k.bx("qb.zellige", -clen * 0.46, -0.82, -0.04, clen * 0.46, 0.02, 0.18, 0.01)
		k.bx("qb.timber.r", -clen * 0.48, -0.98, -0.04, clen * 0.48, -0.80, 0.24, 0.01)
		# Articulated 3-bay gilded Decree scripture triptych & flanking carved pilasters cleanly OUTSIDE the Decree plaque frame (`05`/`06`/`07`/`33` -> ZERO ribs clipping across golden Xanadui script!)
		var bay_h := (DRUM_Y0 - GAL_Y) - 1.55
		var bay_y0 := -bay_h - 0.85
		for px_c: float in [-clen * 0.43, -clen * 0.295, clen * 0.295, clen * 0.43]:
			k.bx("qb.timber.r", px_c - 0.14, bay_y0, -0.02, px_c + 0.14, -0.96, 0.22, 0.01)
			k.bx("qb.gilt.m", px_c - 0.07, bay_y0 + 0.15, 0.18, px_c + 0.07, -1.10, 0.26, 0.0)
		# UNIQUE Order-specific Xanadui Decree scripture verse per bay (`qb.scr.ord.0..7` — 100% unobstructed, recessed inside carved gold border!)
		k.bx("qb.gilt.m", -clen * 0.268, bay_y0 + 0.65, -0.02, clen * 0.268, -1.45, 0.14, 0.01)
		k.panel("qb.scr.ord.%d" % ci, Vector3(-clen * 0.242, bay_y0 + 0.88, 0.16), Vector3(clen * 0.242, bay_y0 + 0.88, 0.16),
			Vector3(clen * 0.242, -1.68, 0.16), Vector3(-clen * 0.242, -1.68, 0.16), Vector3.BACK)
		for sx_m: float in [-1.0, 1.0]:
			k.bx("qb.wheel.broc", sx_m * clen * 0.362 - 0.42, bay_y0 + 0.85, 0.04, sx_m * clen * 0.362 + 0.42, -1.65, 0.14, 0.01)
		# Solid crimson-timber lower cornice sealing the bottom of the clerestory bay cleanly onto the gallery!
		k.bx("qb.timber.r", -clen * 0.48, bay_y0 - 0.28, -0.06, clen * 0.48, bay_y0 + 0.06, 0.28, 0.01)
		k.bx("qb.gilt.m", -clen * 0.46, bay_y0 - 0.34, -0.02, clen * 0.46, bay_y0 - 0.24, 0.30, 0.0)
		k.pop()

	# --- 3. UPPER SCRIBES' & CLERESTORY GALLERY (+7.4 m) ---
	# Walkable octagonal gallery balcony wrapping the outer ambulatory overlooking the Council Chamber!
	var gal_y := fy + GAL_Y
	k.band("qb.plank", _oct_poly(AMBUL_R - 0.2, PI / 8.0), _oct_poly(CHAMBER_R - 0.3, PI / 8.0), gal_y, true)
	k.band("qb.coffer", _oct_poly(AMBUL_R - 0.2, PI / 8.0), _oct_poly(CHAMBER_R - 0.3, PI / 8.0), gal_y - 0.32, false)
	# Carved balustrade & gilded cornice around the gallery's inner rim (leaving North apse & South portal open-height!)
	var g_oct := _oct_poly(CHAMBER_R - 0.2, PI / 8.0)
	for gi in range(8):
		var a0 := g_oct[gi]
		var a1 := g_oct[(gi + 1) % 8]
		var mid := (a0 + a1) * 0.5
		var dvec := (a1 - a0)
		var glen := dvec.length()
		var nrm := Vector2(dvec.y, -dvec.x).normalized()
		if nrm.dot(-mid) < 0.0:
			nrm = -nrm
		var gyaw := atan2(nrm.x, nrm.y)
		k.push(k.at(Vector3(mid.x, gal_y, mid.y), gyaw))
		# Carved timber beam & gilt edge stringcourse
		k.bx("qb.timber.r", -glen * 0.48, -0.35, -0.18, glen * 0.48, 0.04, 0.18, 0.02)
		k.bx("qb.gilt.m", -glen * 0.48, 0.04, -0.16, glen * 0.48, 0.14, 0.22, 0.01)
		# Framed openwork jali balustrade parapet (solid carved wood frame rails + depth!)
		Parts.framed_jali(k, Vector3(0.0, 0.14, 0.0), 0.0, glen * 0.90, 0.96, "qb.jali.wood", "qb.lacq.r", 0.12)
		k.bx("qb.lacq.r", -glen * 0.48, 1.08, -0.10, glen * 0.48, 1.18, 0.10, 0.02)
		# Canonical Xanadui Decree syllabary frieze in DARK MAROON-GOLD (`qb.scr.hall`, kills bright white horizontal strip in `05`/`06`/`07`!)
		k.panel("qb.scr.hall", Vector3(-glen * 0.36, -0.32, 0.20), Vector3(glen * 0.36, -0.32, 0.20), Vector3(glen * 0.36, 0.02, 0.20), Vector3(-glen * 0.36, 0.02, 0.20), Vector3.BACK)
		k.pop()

	# --- 4. THE 9TH SEAT: SULTAN'S ELEVATED EMPTY THRONE & HONOR APSE (NORTH AXIS, -Z) ---
	var ap_z := -14.8
	var dais_h := 1.35
	# Broad 8-step ceremonial marble ascent facing South (+Z) with royal cascading crimson-and-gold ceremonial step runner (`07`, `33`!)
	k.stair("qb.marble.w", 0.0, fy, ap_z + 4.4, 5.6, dais_h / 8.0, 2.8 / 8.0, 8, {"nose": "qb.gilt"})
	k.quad("qb.rug.cr", Vector3(-1.35, fy + 0.04, ap_z + 4.42), Vector3(1.35, fy + 0.04, ap_z + 4.42), Vector3(1.35, fy + dais_h + 0.025, ap_z + 1.58), Vector3(-1.35, fy + dais_h + 0.025, ap_z + 1.58), Vector3(0.0, 0.90, 0.44).normalized())
	for rx_s: float in [-1.42, 1.42]:
		k.quad("qb.gilt", Vector3(rx_s - 0.06, fy + 0.045, ap_z + 4.42), Vector3(rx_s + 0.06, fy + 0.045, ap_z + 4.42), Vector3(rx_s + 0.06, fy + dais_h + 0.03, ap_z + 1.58), Vector3(rx_s - 0.06, fy + dais_h + 0.03, ap_z + 1.58), Vector3(0.0, 0.90, 0.44).normalized())
	# Elevated octagonal-front Honor Dais deck (walkable!)
	k.bx("qb.marble.w", -3.8, fy, ap_z - 2.6, 3.8, fy + dais_h, ap_z + 1.6, 0.03)
	k.bx("qb.gilt", -3.88, fy + dais_h - 0.10, ap_z - 2.66, 3.88, fy + dais_h + 0.02, ap_z + 1.68, 0.01)
	k.quad("qb.rug.cr", Vector3(-2.6, fy + dais_h + 0.015, ap_z - 2.0), Vector3(2.6, fy + dais_h + 0.015, ap_z - 2.0), Vector3(2.6, fy + dais_h + 0.015, ap_z + 1.3), Vector3(-2.6, fy + dais_h + 0.015, ap_z + 1.3), Vector3.UP)
	k.sol_box(-3.8, fy, ap_z - 2.6, 3.8, fy + dais_h, ap_z + 1.6)
	# Recessed Gilt Honor Apse Wall + Sweeping White Marble Side Plinths flush with Honor Dais front edge (ZERO black pier base gaps in `07`/`33`!)
	k.bx("qb.ganch", -4.2, fy, ap_z - 3.3, 4.2, fy + 8.6, ap_z - 2.5, 0.04)
	k.bx("qb.marble.w", -6.5, fy, ap_z - 2.6, -3.75, fy + 1.35, ap_z + 1.56, 0.02)
	k.bx("qb.marble.w", 3.75, fy, ap_z - 2.6, 6.5, fy + 1.35, ap_z + 1.56, 0.02)
	k.bx("qb.gilt.m", -6.54, fy + 1.28, ap_z - 2.64, -3.75, fy + 1.39, ap_z + 1.60, 0.01)
	k.bx("qb.gilt.m", 3.75, fy + 1.28, ap_z - 2.64, 6.54, fy + 1.39, ap_z + 1.60, 0.01)
	k.sol_box(-4.2, fy, ap_z - 3.3, 4.2, fy + 8.6, ap_z - 2.5)
	for sx: float in [-1.0, 1.0]:
		# Rear & Front Gilded Columns supporting the elevated Sovereign Baldaquin Canopy cleanly down to the marble dais (frames the FULL Damsel with Dulcimer & Broken Wheel mural unobstructed!)
		Parts.bracket_column(k, Vector3(sx * 3.5, fy + dais_h, ap_z - 2.2), 6.85, 0.0, "qb.gilt", "qb.gilt", 0.24, true)
		Parts.bracket_column(k, Vector3(sx * 3.35, fy + dais_h, ap_z + 0.05), 6.85, 0.0, "qb.lacq.r", "qb.gilt", 0.18, true)
		Parts.incense_brazier(k, Vector3(sx * 3.2, fy + dais_h, ap_z + 1.15), 0.82)
		Parts.script_stele(k, Vector3(sx * 4.9, fy + 1.35, ap_z - 1.1), sx * -0.25, 0.84)
	# Elevated monumental gilded frame & illuminated Damsel with Dulcimer + Broken Wheel thangka mural (`y = sy + 1.65 .. sy + 6.65` -> ENTIRE Damsel & dulcimer 100% VISIBLE above the low-backed empty Sovereign Throne in `05`, `06`, `07`, `33`!)
	k.bx("qb.gilt", -3.08, fy + dais_h + 1.48, ap_z - 2.55, 3.08, fy + dais_h + 6.82, ap_z - 2.38, 0.04)
	k.panel("qb.damsel", Vector3(-2.78, fy + dais_h + 1.68, ap_z - 2.35), Vector3(2.78, fy + dais_h + 1.68, ap_z - 2.35), Vector3(2.78, fy + dais_h + 6.64, ap_z - 2.35), Vector3(-2.78, fy + dais_h + 6.64, ap_z - 2.35), Vector3.BACK)
	# Sovereign Baldaquin Canopy resting solidly atop all 4 columns!
	Parts.gilt_hip_roof(k, 0.0, fy + dais_h + 6.85, ap_z - 1.10, 7.1, 2.8, 1.05, "qb.roof.gilt", 0.42)
	# The 9th Seat itself — Regal Low-Backed Imperial Takht / Empty Sovereign Golden Throne (ceremonially proportioned so the full Damsel with Dulcimer & fractured Broken Wheel shine unobstructed above it in `07`/`33`!)
	var sy := fy + dais_h
	k.bx("qb.marble.w", -1.52, sy, ap_z - 1.46, 1.52, sy + 0.14, ap_z + 0.18, 0.02)
	k.taper("qb.gilt.m", Parts.rect2(-1.38, ap_z - 1.36, 1.38, ap_z + 0.08), sy + 0.14, Parts.rect2(-1.22, ap_z - 1.28, 1.22, ap_z - 0.02), sy + 0.34, {"top": true})
	k.taper("qb.lacq.r", Parts.rect2(-1.12, ap_z - 1.26, 1.12, ap_z - 0.10), sy + 0.34, Parts.rect2(-1.02, ap_z - 1.20, 1.02, ap_z - 0.16), sy + 0.84, {"top": true})
	k.taper("qb.rug.go", Parts.rect2(-0.92, ap_z - 1.14, 0.92, ap_z - 0.20), sy + 0.84, Parts.rect2(-0.82, ap_z - 1.04, 0.82, ap_z - 0.28), sy + 1.02, {"top": true})
	k.lathe_z("qb.rug.cr", Vector3(-0.76, sy + 1.12, ap_z - 0.96), 0.13, 1.52, 12, true)
	# Low regal carved golden sovereign backrest (`top = sy + 2.02`, with delicate central lotus finial at `2.24` — leaves Damsel with Dulcimer `sy + 2.40..4.80` 100% unobstructed!)
	k.bx("qb.gilt", -1.24, sy + 0.84, ap_z - 1.32, 1.24, sy + 1.88, ap_z - 1.12, 0.04)
	k.taper("qb.gilt", Parts.rect2(-1.28, ap_z - 1.34, 1.28, ap_z - 1.10), sy + 1.88, Parts.rect2(-0.56, ap_z - 1.28, 0.56, ap_z - 1.14), sy + 2.10, {"top": true})
	k.lathe("qb.gilt", PackedVector2Array([Vector2(0.24, sy + 2.08), Vector2(0.14, sy + 2.20), Vector2(0.05, sy + 2.34), Vector2(0.0, sy + 2.38)]), 12)
	k.bx("qb.rug.cr", -1.00, sy + 1.00, ap_z - 1.12, 1.00, sy + 1.78, ap_z - 1.06, 0.01)
	k.bx("qb.gilt", -0.50, sy + 1.24, ap_z - 1.06, 0.50, sy + 1.58, ap_z - 1.02, 0.02)
	for sx: float in [-1.0, 1.0]:
		# Sculpted curved golden dragon-scroll armrests & carved back-post lotus finials!
		k.lathe_at("qb.gilt", Vector2(sx * 1.14, ap_z - 1.22), PackedVector2Array([
			Vector2(0.12, sy + 1.78), Vector2(0.09, sy + 1.94), Vector2(0.14, sy + 2.04), Vector2(0.04, sy + 2.20), Vector2(0.0, sy + 2.26),
		]), 10)
		k.tube("qb.gilt", PackedVector3Array([
			Vector3(sx * 1.06, sy + 1.48, ap_z - 1.18),
			Vector3(sx * 1.08, sy + 1.42, ap_z - 0.68),
			Vector3(sx * 1.08, sy + 1.34, ap_z - 0.22),
			Vector3(sx * 1.05, sy + 1.22, ap_z - 0.10),
		]), [0.092, 0.084, 0.078, 0.064], 10, true)
		k.ball("qb.gilt", Vector3(sx * 1.05, sy + 1.22, ap_z - 0.08), 0.078, 10)
		for sp_arm: float in [-0.92, -0.58, -0.24]:
			k.prism("qb.lacq.r", Parts.reg_poly(8, 0.055, 0.0, Vector2(sx * 1.06, ap_z + sp_arm)), sy + 0.84, sy + 1.38)
	k.sol_box(-1.46, sy, ap_z - 1.44, 1.46, sy + 2.38, ap_z + 0.16)

	# --- 5. ALL 8 DISTINCT PRISMARCH THRONE / DAIS ALCOVES ---
	var seat_degs := [34.0, 70.0, 108.0, 144.0, 216.0, 252.0, 290.0, 326.0]
	for sp in range(8):
		var ord_d: Dictionary = QbMats.ORDERS[sp]
		var oid: String = str(ord_d["id"])
		var ang := deg_to_rad(float(seat_degs[sp]))
		var r_seat := 12.85   # Cleanly 0.55 m further inward from gallery beam -> ZERO canopy/fascia intersection!
		var sx := sin(ang) * r_seat
		var sz := -cos(ang) * r_seat
		var syaw := atan2(-sx, -sz)
		k.push(k.at(Vector3(sx, fy, sz), syaw))

		# 2-Step Raised Order Marble Dais (+0.36 m, extended cleanly to z = +1.72 for comfortable lectern knee clearance!)
		k.bx("qb.marble.w", -2.06, 0.0, -1.52, 2.06, 0.18, 1.84, 0.02)
		k.bx("m." + oid, -1.86, 0.18, -1.34, 1.86, 0.36, 1.62, 0.02)
		k.bx("qb.gilt.m", -1.90, 0.34, -1.38, 1.90, 0.38, 1.66, 0.005)
		k.sol_box(-2.06, 0.0, -1.52, 2.06, 0.36, 1.84)

		# Carved Architectural Reredos Backdrop + TECTONICALLY HONEST FRONT COLUMNS anchoring every Prismarch canopy (`05`, `06`, `07`, `33`!)
		k.bx("b." + oid, -1.72, 0.36, -1.36, 1.72, 5.05, -1.04, 0.03)
		k.bx("t." + oid, -1.40, 0.64, -1.04, 1.40, 4.65, -0.94, 0.01)
		for side: float in [-1.0, 1.0]:
			k.bx("qb.gilt.m", side * 1.56 - 0.14, 0.36, -1.14, side * 1.56 + 0.14, 5.02, -0.84, 0.02)
			# Slender carved front bracket column bearing the canopy's forward corner weight down to the marble dais (ZERO floating cantilevers!)
			Parts.bracket_column(k, Vector3(side * 1.76, 0.36, 0.06), 4.66, 0.0, "qb.lacq.r", "qb.gilt", 0.13, true)
			Parts.framed_jali(k, Vector3(side * 1.76, 0.36, -0.52), -PI * 0.5 * side, 0.96, 2.76, "qb.jali", "qb.marble.w", 0.12)
		# Crisp sculpted matte timber-and-gilt baldaquin cornice resting solidly on all 4 supports!
		k.bx("qb.timber.r", -1.98, 5.02, -1.48, 1.98, 5.26, 0.24, 0.02)
		k.flat("qb.coffer", Parts.rect2(-1.88, -1.38, 1.88, 0.16), 5.01, false)
		k.bx("qb.gilt.m", -2.06, 5.26, -1.54, 2.06, 5.38, 0.30, 0.01)
		k.taper("qb.timber.r", Parts.rect2(-1.94, -1.44, 1.94, 0.20), 5.38, Parts.rect2(-1.25, -1.12, 1.25, -0.14), 5.88, {"top": true})
		k.bx("qb.gilt", -1.28, 5.86, -0.74, 1.28, 6.02, -0.54, 0.02)
		k.sol_box(-1.72, 0.36, -1.36, 1.72, 5.05, -0.94)

		# Vertical Order Banner cleanly separated from jali screen
		Parts.spoke_banner(k, Vector3(1.12, 0.36, -0.80), 0.0, sp, 4.45, 0.58)

		# Sculpted Carved Mahogany & Gilded-Lotus Prismarch Throne (Order silk brocade back — ZERO loud rainbow pinwheels in `07`/`33`!)
		for lx_c: float in [-0.62, 0.62]:
			for lz_c: float in [-0.72, 0.02]:
				var post_h := 2.48 if lz_c < -0.3 else 1.32
				k.lathe_at("qb.timber.r", Vector2(lx_c, lz_c), PackedVector2Array([
					Vector2(0.09, 0.36), Vector2(0.06, 0.68), Vector2(0.085, 0.92), Vector2(0.065, post_h - 0.14), Vector2(0.09, post_h),
				]), 12)
				k.ball("qb.gilt", Vector3(lx_c, post_h + 0.08, lz_c), 0.082, 10, 1.35)
		k.bx("qb.timber.r", -0.68, 0.64, -0.76, 0.68, 0.86, 0.08, 0.025)
		k.bx("qb.gilt.m", -0.70, 0.62, -0.78, 0.70, 0.68, 0.10, 0.01)
		k.taper("wi." + oid, Parts.rect2(-0.58, -0.68, 0.58, 0.02), 0.86, Parts.rect2(-0.50, -0.60, 0.50, -0.06), 1.04, {"top": true})
		k.lathe_z("qb.rug.go", Vector3(-0.46, 1.12, -0.56), 0.09, 0.92, 10, true)
		k.bx("qb.timber.r", -0.64, 0.86, -0.80, 0.64, 2.24, -0.68, 0.025)
		k.bx("wi." + oid, -0.52, 1.04, -0.69, 0.52, 2.08, -0.63, 0.01)
		k.bx("qb.gilt.m", -0.56, 1.00, -0.70, 0.56, 2.12, -0.66, 0.01)
		k.taper("qb.gilt", Parts.rect2(-0.74, -0.82, 0.74, -0.64), 2.24, Parts.rect2(-0.42, -0.80, 0.42, -0.66), 2.52, {"top": true})
		k.taper("qb.gilt.m", Parts.rect2(-0.36, -0.79, 0.36, -0.67), 2.52, Parts.rect2(-0.12, -0.77, 0.12, -0.69), 2.74, {"top": true})
		for side: float in [-1.0, 1.0]:
			# Sculpted curved mahogany scroll armrests & carved lotus side rails (replaces flat boxy slab arms in `07`/`33`!)
			k.tube("qb.timber.r", PackedVector3Array([
				Vector3(side * 0.62, 1.38, -0.70), Vector3(side * 0.64, 1.32, -0.34), Vector3(side * 0.64, 1.24, 0.02), Vector3(side * 0.62, 1.15, 0.09),
			]), [0.068, 0.062, 0.058, 0.048], 8, true)
			k.ball("qb.gilt", Vector3(side * 0.62, 1.16, 0.11), 0.058, 8)
			k.bx("qb.gilt.m", side * 0.62 - 0.035, 0.86, -0.64, side * 0.62 + 0.035, 1.28, -0.58, 0.01)
			k.bx("qb.gilt.m", side * 0.62 - 0.035, 0.86, -0.36, side * 0.62 + 0.035, 1.26, -0.30, 0.01)
		k.sol_box(-0.72, 0.36, -0.84, 0.72, 2.72, 0.12)

		# Sculpted Carved Timber Reading Desk Lectern positioned with comfortable knee clearance (`z = 0.94..1.44`!)
		k.bx("qb.timber.r", -0.46, 0.36, 0.96, 0.46, 0.52, 1.36, 0.02)
		k.taper("qb.timber", Parts.rect2(-0.34, 1.04, 0.34, 1.28), 0.52, Parts.rect2(-0.26, 1.08, 0.26, 1.24), 1.24, {"top": true})
		k.bx("qb.timber.r", -0.56, 1.24, 0.90, 0.56, 1.36, 1.42, 0.02)
		k.bx("qb.gilt.m", -0.58, 1.34, 0.90, 0.58, 1.41, 0.96, 0.01)
		k.panel("qb.scr.frieze", Vector3(-0.34, 1.38, 1.00), Vector3(0.30, 1.38, 1.00), Vector3(0.30, 1.38, 1.34), Vector3(-0.34, 1.38, 1.34), Vector3.UP)
		k.bx("qb.gilt", -0.36, 1.36, 0.97, 0.32, 1.42, 1.02, 0.01)
		k.lathe_at("qb.bronze", Vector2(0.42, 1.10), PackedVector2Array([Vector2(0.06, 1.36), Vector2(0.045, 1.46), Vector2(0.018, 1.54), Vector2(0.026, 1.58)]), 10)
		k.lathe_at("qb.gilt", Vector2(-0.44, 1.14), PackedVector2Array([Vector2(0.055, 1.36), Vector2(0.028, 1.44), Vector2(0.068, 1.50), Vector2(0.045, 1.52)]), 10)
		k.ball("qb.lamp.in", Vector3(-0.44, 1.54, 1.14), 0.026, 6)
		k.sol_box(-0.54, 0.36, 0.92, 0.54, 1.42, 1.42)

		# Dedicated Glowing Order Sanctuary Fixture hanging above the Prismarch's lectern
		Parts.hanging_lantern(k, Vector3(0.0, 5.00, 0.15), 1.22, 0.86, "g." + oid)
		k.pop()

	# --- 6. ACOUSTIC INCENSE BRAZIERS & HANGING CHIME RACKS AROUND BROKEN WHEEL ---
	for bi in range(4):
		var ba := float(bi) * PI * 0.5 + PI * 0.25
		Parts.incense_brazier(k, Vector3(cos(ba) * 8.6, fy, sin(ba) * 8.6), 0.95)

	# --- 7. SOARING VAULTED OCTAGONAL LOTUS DOME INTERIOR, 8 GILDED RIBS, LUMINOUS CROWN OCULUS & PRISMATIC SHAFTS ---
	var d_base := fy + DRUM_Y1 - 0.10
	# 4-tier vaulted octagonal lotus dome shell rising cleanly +6.4 m above the stained-glass drum!
	var v_rings := [
		[DRUM_R + 0.15, d_base, "qb.gilt.m"],
		[DRUM_R - 1.15, d_base + 1.90, "qb.coffer"],
		[DRUM_R - 2.95, d_base + 3.85, "qb.stars"],
		[DRUM_R - 5.10, d_base + 5.45, "qb.coffer"],
		[3.55, d_base + 6.35, "qb.gilt"],
	]
	for vi in range(v_rings.size() - 1):
		var r0 := float(v_rings[vi][0])
		var y0 := float(v_rings[vi][1])
		var r1 := float(v_rings[vi + 1][0])
		var y1 := float(v_rings[vi + 1][1])
		var mk := str(v_rings[vi + 1][2])
		var p_lo := _oct_poly(r0, PI / 8.0)
		var p_hi := _oct_poly(r1, PI / 8.0)
		# Inward-facing sloped vault facet quads + gilded stepped lotus cornice ring!
		for fi in range(8):
			var fj := (fi + 1) % 8
			var a0 := Vector3(p_lo[fi].x, y0, p_lo[fi].y)
			var a1 := Vector3(p_lo[fj].x, y0, p_lo[fj].y)
			var b1 := Vector3(p_hi[fj].x, y1, p_hi[fj].y)
			var b0 := Vector3(p_hi[fi].x, y1, p_hi[fi].y)
			var in_n := (a1 - a0).cross(b0 - a0).normalized()
			if in_n.dot(Vector3(-a0.x, -1.0, -a0.z)) < 0.0:
				in_n = -in_n
			k.quad(mk, a0, a1, b1, b0, in_n)
		k.band("qb.gilt", _oct_poly(r1 + 0.28, PI / 8.0), _oct_poly(r1 - 0.14, PI / 8.0), y1 - 0.04, false)
	# 8 Sweeping Gilded Meridian Dome Ribs seated cleanly onto carved corner corbel capitals up to the Crown Oculus!
	for ri in range(8):
		var ra := PI / 8.0 + float(ri) * PI * 0.25
		var cx := cos(ra)
		var cz := sin(ra)
		# Carved stone-and-gilt springer corbel capital seating every vault rib solidly onto the drum corner!
		k.push(k.at(Vector3(cx * (DRUM_R - 0.05), d_base - 0.48, cz * (DRUM_R - 0.05)), atan2(-cx, -cz)))
		k.bx("qb.gilt.m", -0.44, 0.0, -0.42, 0.44, 0.48, 0.46, 0.03)
		k.bx("qb.gilt", -0.52, 0.44, -0.46, 0.52, 0.62, 0.52, 0.02)
		k.pop()
		var rib_arc := PackedVector3Array([
			Vector3(cx * (DRUM_R - 0.08), d_base + 0.04, cz * (DRUM_R - 0.08)),
			Vector3(cx * (DRUM_R - 1.28), d_base + 1.88, cz * (DRUM_R - 1.28)),
			Vector3(cx * (DRUM_R - 3.06), d_base + 3.82, cz * (DRUM_R - 3.06)),
			Vector3(cx * (DRUM_R - 5.16), d_base + 5.42, cz * (DRUM_R - 5.16)),
			Vector3(cx * 3.45, d_base + 6.32, cz * 3.45),
		])
		k.tube("qb.gilt", rib_arc, 0.26, 8, true)
	# Luminous Prismatic Stained-Glass Crown Oculus Medallion at the dome's zenith + inner golden eight-spoked filigree!
	var oc_y := d_base + 6.35
	k.flat("qb.stained", _oct_poly(3.65, PI / 8.0), oc_y + 0.12, false)
	k.band("qb.gilt", Parts.reg_poly(24, 3.45), Parts.reg_poly(24, 3.10), oc_y - 0.02, false)
	k.band("qb.gilt", Parts.reg_poly(16, 0.85), Parts.reg_poly(16, 0.10), oc_y - 0.04, false)
	for spi in range(8):
		var sa := float(spi) * PI * 0.25
		k.push(k.at(Vector3(0.0, oc_y - 0.04, 0.0), sa))
		k.bx("qb.gilt", -0.09, -0.08, 0.70, 0.09, 0.06, 3.15, 0.01)
		k.pop()

	# PHYSICALLY CONSISTENT SINGLE-SUN TRUE PRISMATIC RAINBOW SHAFTS STRICTLY ANCHORED INSIDE VISIBLE STAINED-GLASS APERTURES (`05` Rainbow Temple: clean center-of-window origins, zero cornice grazing!)
	var sun_ray := Vector3(0.46, -1.00, 0.20).normalized()
	var shaft_specs := [[6, "vi"], [7, "tq"]]
	for ss: Array in shaft_specs:
		var sp: int = int(ss[0])
		var beam_oid: String = str(ss[1])
		var ang := float(sp) * PI * 0.25
		var dx := sin(ang)
		var dz := -cos(ang)
		# Pull beam origin cleanly inside the central stained-glass lancet pane (`DRUM_R - 0.42`, mid-glass height `DRUM_Y0 + 3.05`)!
		var top_c := Vector3(dx * (DRUM_R - 0.42), fy + DRUM_Y0 + 3.05, dz * (DRUM_R - 0.42))
		var t_hit := (fy + 0.06 - top_c.y) / sun_ray.y
		var bot_c := top_c + sun_ray * t_hit
		var perp := Vector3(-sun_ray.z, 0.0, sun_ray.x).normalized()
		var w_top := 0.86
		var w_bot := 1.66
		for cross_i in range(2):
			var sv := perp if cross_i == 0 else Vector3(sun_ray.x, 0.0, sun_ray.z).normalized() * 0.46
			var nrm := (top_c - bot_c).cross(sv).normalized()
			k.panel("sh." + beam_oid, bot_c - sv * w_bot, bot_c + sv * w_bot, top_c + sv * w_top, top_c - sv * w_top, nrm)
		# Vivid double-layered jewel stained-glass floor caustics projected RIGHT where the parallel sunbeam strikes the honed marble floor!
		var cf_c := Vector3(bot_c.x, fy + 0.058, bot_c.z)
		var fwd_f := Vector3(sun_ray.x, 0.0, sun_ray.z).normalized()
		k.panel("ca." + beam_oid,
			cf_c - perp * 2.0 - fwd_f * 2.7, cf_c + perp * 2.0 - fwd_f * 2.7,
			cf_c + perp * 2.0 + fwd_f * 2.7, cf_c - perp * 2.0 + fwd_f * 2.7, Vector3.UP)
		k.panel("ca." + beam_oid,
			cf_c + Vector3(0.0, 0.004, 0.0) - perp * 1.3 - fwd_f * 1.8, cf_c + Vector3(0.0, 0.004, 0.0) + perp * 1.3 - fwd_f * 1.8,
			cf_c + Vector3(0.0, 0.004, 0.0) + perp * 1.3 + fwd_f * 1.8, cf_c + Vector3(0.0, 0.004, 0.0) - perp * 1.3 + fwd_f * 1.8, Vector3.UP)
	# Matching strictly parallel ruby-amber/golden Zenith Oculus sunbeam + radiant warm floor caustic pool!
	var oc_top := Vector3(0.0, oc_y - 0.08, 0.0)
	var oc_hit := oc_top + sun_ray * ((fy + 0.06 - oc_top.y) / sun_ray.y)
	var oc_perp := Vector3(-sun_ray.z, 0.0, sun_ray.x).normalized()
	for ci_o in range(2):
		var sv_o := oc_perp if ci_o == 0 else Vector3(sun_ray.x, 0.0, sun_ray.z).normalized() * 0.46
		var nrm_o := (oc_top - oc_hit).cross(sv_o).normalized()
		k.panel("sh.sf" if ci_o == 0 else "sh.go", oc_hit - sv_o * 1.65, oc_hit + sv_o * 1.65, oc_top + sv_o * 0.98, oc_top - sv_o * 0.98, nrm_o)
	var ocf := Vector3(oc_hit.x, fy + 0.060, oc_hit.z)
	var ocf_fwd := Vector3(sun_ray.x, 0.0, sun_ray.z).normalized()
	k.panel("ca.sf",
		ocf - oc_perp * 1.9 - ocf_fwd * 2.5, ocf + oc_perp * 1.9 - ocf_fwd * 2.5,
		ocf + oc_perp * 1.9 + ocf_fwd * 2.5, ocf - oc_perp * 1.9 + ocf_fwd * 2.5, Vector3.UP)


static func _build_lights(root: Node3D, lights_out: Array) -> void:
	var fy := PODIUM_H
	var warm := Color(1.0, 0.80, 0.48)
	var gold := Color(1.0, 0.78, 0.40)
	var ember_c := Color(1.0, 0.56, 0.20)

	# 1. Grand Oculus central downward key light (SHADOW-CASTING, dramatic daylight & electrified night presence!)
	Parts.add_spot(root, lights_out, Vector3(0.0, fy + DRUM_Y1 + 5.2, 0.0), Vector3(0.0, fy, 0.0),
		Color(1.0, 0.90, 0.70), 8.2, 6.4, 38.0, 58.0, true)
	# Warm upward vault light illuminating the 8 gilded lotus dome ribs & coffered dome tiers!
	Parts.add_light(root, lights_out, Vector3(0.0, fy + DRUM_Y1 + 2.4, 0.0), Color(1.0, 0.84, 0.50), 2.8, 6.2, 22.0, false, 1.35, 0.08)
	# Central Broken Wheel floor medallion & Meshy Prismatic Council Altar jewel uplight (low specular -> ZERO blown-out white reflection stripe in `06`!)
	Parts.add_light(root, lights_out, Vector3(0.0, fy + 5.5, 0.0), warm, 2.4, 4.2, 24.0, false, 1.48, 0.06)
	Parts.add_light(root, lights_out, Vector3(0.0, fy + 2.6, 1.8), Color(1.0, 0.88, 0.62), 2.0, 3.6, 12.0, false, 1.60, 0.06)

	# 2. LUMINOUS HEART OF CHAMBER: Shadow-casting golden honor spot grounding Sultan's Throne, Council Altar & Monks (`05`, `06`, `07`, `33`)!
	Parts.add_spot(root, lights_out, Vector3(0.0, fy + 11.2, -9.2), Vector3(0.0, fy + 4.4, -17.0),
		Color(1.0, 0.86, 0.50), 7.8, 12.2, 22.0, 42.0, true)
	Parts.add_light(root, lights_out, Vector3(0.0, fy + 4.6, -12.8), Color(1.0, 0.84, 0.48), 2.2, 4.6, 15.0, false, 1.50, 0.06)

	# 3. Warm ember pools inside the 4 floor incense braziers around the Broken Wheel (ultra-low specular -> ZERO blurry orange floor dots in `05`/`06`!)
	for bi in range(4):
		var ba := float(bi) * PI * 0.5 + PI * 0.25
		Parts.add_light(root, lights_out, Vector3(cos(ba) * 8.6, fy + 1.8, sin(ba) * 8.6), ember_c, 0.35, 2.4, 9.5, false, 1.72, 0.04)

	# 4. 8 Order-tinted Prismarch Alcove accent pools (`spec = 0.0` -> ZERO plastic specular hotspot on alcove back wall in `33`!)
	var seat_degs := [34.0, 70.0, 108.0, 144.0, 216.0, 252.0, 290.0, 326.0]
	for sp in range(8):
		var ord_d: Dictionary = QbMats.ORDERS[sp]
		var gv: Vector3 = ord_d["glow"]
		var col := Color(gv.x, gv.y, gv.z).lerp(warm, 0.34)
		var ang := deg_to_rad(float(seat_degs[sp]))
		var pos := Vector3(sin(ang) * 12.2, fy + 3.4, -cos(ang) * 12.2)
		Parts.add_light(root, lights_out, pos, col, 1.0, 2.4, 10.5, false, 1.72, 0.0)

	# 5. Exterior Monumental Night Electrification: Ceremonial Stairs, Podium, Porticos, Xanadui Lintels & Tier Uplights!
	for side_i in range(4):
		var a := float(side_i) * PI * 0.5
		var dx := sin(a)
		var dz := cos(a)
		# Portico soffit & Xanadui script lintel warm flood
		Parts.add_light(root, lights_out, Vector3(dx * 25.4, fy + 5.2, dz * 25.4), warm, 0.3, 5.2, 22.0, false, 1.48)
		# Ceremonial 22-step stairway & marble podium grazing warm pool
		Parts.add_light(root, lights_out, Vector3(dx * 32.8, 3.2, dz * 32.8), gold, 0.0, 4.8, 22.0, false, 1.52)
		# Exterior architectural upward floodlight grazing battered exterior tiers & gilt eaves (tightened so ZERO bleed inside Council Chamber!)
		var src := Vector3(dx * 31.5, 3.0, dz * 31.5)
		var tgt := Vector3(dx * 21.5, fy + 18.0, dz * 21.5)
		Parts.add_spot(root, lights_out, src, tgt, gold, 0.0, 6.4, 34.0, 44.0, false)

	# 6. Four diagonal uplights grazing corner chortens, upper 8-Order Banners & Golden Lotus Dome Crown (`02`, `04`!) + South foreground Stele & Guardian Lion warm accents!
	for di in range(4):
		var a := float(di) * PI * 0.5 + PI * 0.25
		var cx := sin(a)
		var cz := cos(a)
		Parts.add_light(root, lights_out, Vector3(cx * 36.2, 4.8, cz * 36.2), warm, 0.0, 2.4, 20.0, false, 1.62)
		Parts.add_spot(root, lights_out, Vector3(cx * 16.8, fy + 16.2, cz * 16.8), Vector3(cx * 3.8, fy + 27.5, cz * 3.8),
			Color(1.0, 0.84, 0.46), 0.0, 6.6, 26.0, 50.0, false)
		Parts.add_light(root, lights_out, Vector3(cx * 12.6, fy + 27.8, cz * 12.6), Color(1.0, 0.84, 0.46), 0.0, 4.6, 22.0, false, 1.52, 0.14)
	for sx_f: float in [-1.0, 1.0]:
		Parts.add_light(root, lights_out, Vector3(sx_f * 10.6, 2.1, 41.4), warm, 0.0, 1.8, 9.5, false, 1.65, 0.10)
		Parts.add_light(root, lights_out, Vector3(sx_f * 20.0, 2.4, 39.8), warm, 0.0, 1.8, 9.5, false, 1.65, 0.08)
