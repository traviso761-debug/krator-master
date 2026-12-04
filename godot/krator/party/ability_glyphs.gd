class_name KAbilityGlyphs
extends RefCounted
## The ability bar's icons (krator/party/ability_bar.gd), drawn as strokes: no image files. Each glyph is drawn in a box
## of half-size `r` round `c` (x right, y down), in one colour and stroke width, so a dark wide pass under a light thin
## one gives it an outline. An unknown name draws a ring with a dot.
##
##   KAbilityGlyphs.draw(canvas_item, "sweep", centre, 20.0, Color.WHITE, 2.4)

static func draw(ci: CanvasItem, glyph: String, c: Vector2, r: float, col: Color, w: float) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * r
	var L := func(pts: Array) -> void:
		var pv := PackedVector2Array()
		for q: Vector2 in pts:
			pv.append(c + q * r)
		ci.draw_polyline(pv, col, w, true)
	var A := func(cx: float, cy: float, rad: float, a0: float, a1: float) -> void:
		ci.draw_arc(c + Vector2(cx, cy) * r, rad * r, a0, a1, 24, col, w, true)
	var head := func(at: Vector2, dir: Vector2, s: float) -> void:
		var d := dir.normalized()
		var n := Vector2(-d.y, d.x)
		L.call([at - d * s + n * s * 0.7, at, at - d * s - n * s * 0.7])
	match glyph:
		"parry":
			# two blades crossed at their middles, guards
			L.call([Vector2(-0.8, 0.8), Vector2(0.8, -0.8)])
			L.call([Vector2(0.8, 0.8), Vector2(-0.8, -0.8)])
			L.call([Vector2(-0.75, 0.35), Vector2(-0.35, 0.75)])
			L.call([Vector2(0.75, 0.35), Vector2(0.35, 0.75)])
		"block":
			# a heater shield, a boss line
			L.call([Vector2(-0.65, -0.75), Vector2(0.65, -0.75), Vector2(0.65, 0.0), Vector2(0.0, 0.85), Vector2(-0.65, 0.0), Vector2(-0.65, -0.75)])
			L.call([Vector2(0.0, -0.75), Vector2(0.0, 0.85)])
			L.call([Vector2(-0.65, -0.2), Vector2(0.65, -0.2)])
		"dodge":
			# a body leaning out of a line, the step's arc
			ci.draw_circle(P.call(0.25, -0.62), 0.16 * r, col)
			L.call([Vector2(0.2, -0.42), Vector2(0.05, 0.15), Vector2(0.35, 0.8)])
			L.call([Vector2(0.05, 0.15), Vector2(-0.3, 0.8)])
			A.call(-0.35, 0.0, 0.55, -PI * 0.75, -PI * 0.2)
			L.call([Vector2(-0.85, -0.15), Vector2(-0.35, -0.15)])
			L.call([Vector2(-0.85, 0.15), Vector2(-0.45, 0.15)])
		"fist":
			# a fist from the front: four knuckles over a thumb
			L.call([Vector2(-0.6, -0.35), Vector2(-0.6, 0.45), Vector2(-0.25, 0.75), Vector2(0.45, 0.75), Vector2(0.65, 0.45), Vector2(0.65, -0.35)])
			for i in 4:
				var x := -0.6 + 0.3125 * float(i)
				A.call(x + 0.156, -0.35, 0.156, PI, TAU)
			L.call([Vector2(-0.6, 0.12), Vector2(0.2, 0.12), Vector2(0.3, 0.35)])
		"elbow":
			L.call([Vector2(-0.8, -0.6), Vector2(0.35, 0.3), Vector2(-0.3, 0.85)])
			ci.draw_circle(P.call(0.35, 0.3), 0.14 * r, col)
			L.call([Vector2(0.55, -0.1), Vector2(0.85, -0.35)])
			L.call([Vector2(0.62, 0.3), Vector2(0.92, 0.3)])
		"knee":
			L.call([Vector2(-0.5, -0.85), Vector2(-0.2, 0.0), Vector2(0.45, -0.25)])
			L.call([Vector2(-0.2, 0.0), Vector2(-0.45, 0.85)])
			ci.draw_circle(P.call(0.45, -0.25), 0.14 * r, col)
			L.call([Vector2(0.7, -0.55), Vector2(0.9, -0.75)])
		"kick":
			# a leg up and out, a boot, speed lines
			L.call([Vector2(-0.7, 0.85), Vector2(-0.3, 0.1), Vector2(0.55, -0.35)])
			L.call([Vector2(0.55, -0.35), Vector2(0.75, -0.6), Vector2(0.9, -0.25), Vector2(0.55, -0.35)])
			L.call([Vector2(-0.85, -0.45), Vector2(-0.3, -0.45)])
			L.call([Vector2(-0.75, -0.15), Vector2(-0.35, -0.15)])
		"sweep":
			# a low arc along the ground, its arrow, the ground
			A.call(0.0, 0.05, 0.75, PI * 0.15, PI * 0.85)
			head.call(c + Vector2(-0.67, 0.4) * r, Vector2(-0.6, -0.6), 0.3 * r)
			L.call([Vector2(-0.9, 0.85), Vector2(0.9, 0.85)])
			L.call([Vector2(0.0, -0.85), Vector2(0.0, 0.0), Vector2(0.3, 0.35)])
			ci.draw_circle(P.call(0.0, -0.85), 0.01, col)
		"slash":
			# a blade's arc and its edge's trail
			A.call(-0.5, 0.5, 1.1, -PI * 0.5, 0.0)
			A.call(-0.5, 0.5, 0.75, -PI * 0.45, -PI * 0.05)
			L.call([Vector2(0.45, -0.8), Vector2(0.85, -0.45)])
		"thrust":
			L.call([Vector2(-0.9, 0.0), Vector2(0.7, 0.0)])
			L.call([Vector2(0.45, -0.22), Vector2(0.9, 0.0), Vector2(0.45, 0.22), Vector2(0.45, -0.22)])
			L.call([Vector2(-0.55, -0.3), Vector2(-0.55, 0.3)])
		"axe":
			L.call([Vector2(-0.6, 0.85), Vector2(0.35, -0.65)])
			L.call([Vector2(0.05, -0.85), Vector2(0.75, -0.3), Vector2(0.65, 0.05), Vector2(0.25, -0.2)])
		"hammer":
			L.call([Vector2(-0.6, 0.85), Vector2(0.25, -0.35)])
			L.call([Vector2(-0.05, -0.85), Vector2(0.75, -0.25), Vector2(0.45, 0.15), Vector2(-0.35, -0.45), Vector2(-0.05, -0.85)])
		"shield_bash":
			L.call([Vector2(-0.3, -0.75), Vector2(0.35, -0.75), Vector2(0.35, 0.1), Vector2(0.0, 0.75), Vector2(-0.3, 0.1), Vector2(-0.3, -0.75)])
			L.call([Vector2(0.55, -0.4), Vector2(0.9, -0.4)])
			L.call([Vector2(0.55, 0.0), Vector2(0.95, 0.0)])
			L.call([Vector2(0.55, 0.4), Vector2(0.9, 0.4)])
		"counter":
			A.call(0.0, 0.0, 0.65, PI * 0.1, PI * 1.6)
			head.call(c + Vector2(cos(PI * 1.6), sin(PI * 1.6)) * 0.65 * r, Vector2(1.0, -0.2), 0.28 * r)
			L.call([Vector2(-0.2, 0.0), Vector2(0.3, 0.0)])
		"claw":
			for i in 3:
				var x := -0.5 + 0.45 * float(i)
				L.call([Vector2(x - 0.15, -0.8), Vector2(x + 0.05, -0.1), Vector2(x + 0.25, 0.8)])
		"burst":
			for i in 10:
				var a := TAU * float(i) / 10.0
				var r0 := 0.3 if i % 2 == 0 else 0.45
				L.call([Vector2(cos(a), sin(a)) * r0, Vector2(cos(a), sin(a)) * (0.9 if i % 2 == 0 else 0.7)])
			ci.draw_circle(c, 0.2 * r, col)
		"bolt":
			L.call([Vector2(0.25, -0.9), Vector2(-0.35, 0.05), Vector2(0.1, 0.05), Vector2(-0.25, 0.9), Vector2(0.45, -0.2), Vector2(0.0, -0.2), Vector2(0.25, -0.9)])
		"gun":
			# a pistol side on
			L.call([Vector2(-0.85, -0.45), Vector2(0.85, -0.45), Vector2(0.85, -0.12), Vector2(-0.1, -0.12), Vector2(-0.25, 0.75), Vector2(-0.7, 0.75), Vector2(-0.55, -0.12), Vector2(-0.85, -0.12), Vector2(-0.85, -0.45)])
			L.call([Vector2(-0.1, -0.12), Vector2(0.0, 0.2), Vector2(-0.2, 0.25)])
		"grenade":
			ci.draw_arc(P.call(-0.05, 0.2), 0.55 * r, 0.0, TAU, 28, col, w, true)
			L.call([Vector2(-0.25, -0.35), Vector2(-0.25, -0.6), Vector2(0.15, -0.6), Vector2(0.15, -0.35)])
			ci.draw_arc(P.call(0.45, -0.7), 0.18 * r, 0.0, TAU, 16, col, w, true)
			L.call([Vector2(-0.45, 0.2), Vector2(0.35, 0.2)])
		"beam":
			L.call([Vector2(-0.9, 0.55), Vector2(0.35, -0.3)])
			L.call([Vector2(-0.9, 0.3), Vector2(0.25, -0.45)])
			for i in 8:
				var a := TAU * float(i) / 8.0
				L.call([Vector2(0.55, -0.45) + Vector2(cos(a), sin(a)) * 0.12, Vector2(0.55, -0.45) + Vector2(cos(a), sin(a)) * 0.38])
		"mine":
			L.call([Vector2(-0.8, 0.55), Vector2(0.8, 0.55)])
			L.call([Vector2(-0.6, 0.55), Vector2(-0.45, 0.15), Vector2(0.45, 0.15), Vector2(0.6, 0.55)])
			L.call([Vector2(0.0, 0.15), Vector2(0.0, -0.3)])
			L.call([Vector2(-0.3, 0.15), Vector2(-0.4, -0.15)])
			L.call([Vector2(0.3, 0.15), Vector2(0.4, -0.15)])
			ci.draw_circle(P.call(0.0, -0.4), 0.11 * r, col)
		"launcher":
			# a tube cocked up, the mine's arc dotted, the mine
			L.call([Vector2(-0.9, 0.75), Vector2(-0.35, 0.2)])
			L.call([Vector2(-0.75, 0.9), Vector2(-0.2, 0.35)])
			for i in 5:
				var u := float(i) / 4.0
				var q := Vector2(-0.25 + 1.0 * u, 0.15 - 1.3 * u * (1.0 - u))
				ci.draw_circle(c + q * r, 0.06 * r, col)
			L.call([Vector2(0.55, 0.75), Vector2(0.95, 0.75)])
			L.call([Vector2(0.6, 0.75), Vector2(0.67, 0.55), Vector2(0.85, 0.55), Vector2(0.9, 0.75)])
		"chain":
			# three marks, lightning between them
			for q: Vector2 in [Vector2(-0.7, 0.55), Vector2(0.05, -0.55), Vector2(0.75, 0.45)]:
				ci.draw_circle(c + q * r, 0.14 * r, col)
			L.call([Vector2(-0.7, 0.55), Vector2(-0.45, -0.05), Vector2(-0.25, 0.1), Vector2(0.05, -0.55)])
			L.call([Vector2(0.05, -0.55), Vector2(0.25, 0.05), Vector2(0.45, -0.05), Vector2(0.75, 0.45)])
		"grapple":
			# a line out to a three-pronged claw
			L.call([Vector2(-0.9, 0.8), Vector2(0.15, -0.25)])
			L.call([Vector2(0.15, -0.25), Vector2(0.6, -0.7)])
			A.call(0.6, -0.35, 0.35, -PI * 0.5, PI * 0.35)
			A.call(0.25, -0.7, 0.35, PI * 0.65, PI * 1.5)
			L.call([Vector2(0.6, -0.7), Vector2(0.85, -0.95)])
		"blink":
			for i in 8:
				var a0 := TAU * float(i) / 8.0
				ci.draw_arc(c, 0.8 * r, a0, a0 + TAU / 16.0, 6, col, w, true)
			for i in 4:
				var a := TAU * float(i) / 4.0 + PI * 0.25
				L.call([Vector2(cos(a), sin(a)) * 0.1, Vector2(cos(a), sin(a)) * 0.45])
			ci.draw_circle(c, 0.12 * r, col)
		"bubble":
			var hx: Array = []
			for i in 7:
				var a := TAU * float(i) / 6.0 - PI * 0.5
				hx.append(Vector2(cos(a), sin(a)) * 0.85)
			L.call(hx)
			L.call([Vector2(-0.35, 0.05), Vector2(-0.05, 0.35), Vector2(0.45, -0.25)])
		"raiders":
			for q: Vector2 in [Vector2(-0.5, 0.0), Vector2(0.0, -0.25), Vector2(0.5, 0.0)]:
				ci.draw_circle(c + (q + Vector2(0.0, -0.35)) * r, 0.14 * r, col)
				L.call([q + Vector2(-0.22, 0.75), q + Vector2(-0.2, 0.0), q + Vector2(0.2, 0.0), q + Vector2(0.22, 0.75)])
		"stalker":
			L.call([Vector2(-0.45, -0.3), Vector2(0.45, -0.3), Vector2(0.55, 0.15), Vector2(-0.55, 0.15), Vector2(-0.45, -0.3)])
			L.call([Vector2(-0.4, 0.15), Vector2(-0.8, 0.85)])
			L.call([Vector2(0.4, 0.15), Vector2(0.8, 0.85)])
			L.call([Vector2(0.0, 0.15), Vector2(0.0, 0.85)])
			L.call([Vector2(-0.2, -0.3), Vector2(-0.2, -0.65), Vector2(0.2, -0.65), Vector2(0.2, -0.3)])
			ci.draw_circle(P.call(0.0, -0.48), 0.07 * r, col)
		"heal":
			L.call([Vector2(-0.25, -0.75), Vector2(0.25, -0.75), Vector2(0.25, -0.25), Vector2(0.75, -0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.25),
				Vector2(0.25, 0.75), Vector2(-0.25, 0.75), Vector2(-0.25, 0.25), Vector2(-0.75, 0.25), Vector2(-0.75, -0.25), Vector2(-0.25, -0.25), Vector2(-0.25, -0.75)])
		"sneak":
			# a footprint on tiptoe: the ball of the foot and three toes, light
			A.call(0.0, 0.25, 0.32, 0.0, TAU)
			A.call(-0.32, -0.3, 0.1, 0.0, TAU)
			A.call(0.0, -0.42, 0.1, 0.0, TAU)
			A.call(0.32, -0.3, 0.1, 0.0, TAU)
			L.call([Vector2(-0.75, 0.8), Vector2(-0.3, 0.8)])
			L.call([Vector2(0.3, 0.8), Vector2(0.75, 0.8)])
		"rally":
			# a banner on its pole, its fly forked
			L.call([Vector2(-0.45, 0.9), Vector2(-0.45, -0.85)])
			L.call([Vector2(-0.45, -0.8), Vector2(0.7, -0.8), Vector2(0.4, -0.5), Vector2(0.7, -0.2), Vector2(-0.45, -0.2)])
			ci.draw_circle(P.call(-0.45, -0.88), 0.08 * r, col)
		"hourglass":
			# two cones point to point, sand in the lower
			L.call([Vector2(-0.55, -0.8), Vector2(0.55, -0.8), Vector2(0.06, 0.0), Vector2(0.55, 0.8), Vector2(-0.55, 0.8), Vector2(-0.06, 0.0), Vector2(-0.55, -0.8)])
			L.call([Vector2(-0.3, 0.6), Vector2(0.3, 0.6)])
		"pulse":
			# a heart's trace across the tile
			L.call([Vector2(-0.9, 0.1), Vector2(-0.45, 0.1), Vector2(-0.3, -0.25), Vector2(-0.1, 0.55), Vector2(0.15, -0.75), Vector2(0.35, 0.1), Vector2(0.9, 0.1)])
		"bandage":
			# a roll of cloth, its tail wound out, a cross on it
			A.call(-0.2, -0.05, 0.5, 0.0, TAU)
			A.call(-0.2, -0.05, 0.2, 0.0, TAU)
			L.call([Vector2(0.3, -0.05), Vector2(0.3, 0.55), Vector2(0.85, 0.75)])
			L.call([Vector2(-0.2, -0.75), Vector2(-0.2, -0.6)])
			L.call([Vector2(0.55, 0.15), Vector2(0.55, 0.45)])
			L.call([Vector2(0.4, 0.3), Vector2(0.7, 0.3)])
		"splint":
			# a leg between two boards, bound twice
			L.call([Vector2(-0.12, -0.85), Vector2(-0.12, 0.85)])
			L.call([Vector2(0.12, -0.85), Vector2(0.12, 0.85)])
			L.call([Vector2(-0.45, -0.75), Vector2(-0.45, 0.75)])
			L.call([Vector2(0.45, -0.75), Vector2(0.45, 0.75)])
			L.call([Vector2(-0.55, -0.35), Vector2(0.55, -0.35)])
			L.call([Vector2(-0.55, 0.35), Vector2(0.55, 0.35)])
		"wrench":
			# an open-ended spanner across the tile
			L.call([Vector2(-0.55, 0.55), Vector2(0.25, -0.25)])
			L.call([Vector2(-0.7, 0.4), Vector2(-0.4, 0.7)])
			A.call(0.42, -0.42, 0.32, PI * 0.95, PI * 2.55)
			ci.draw_circle(P.call(-0.62, 0.62), 0.08 * r, col)
		"stone":
			# a rough stone thrown, its path behind it
			L.call([Vector2(0.1, -0.15), Vector2(0.55, -0.35), Vector2(0.85, -0.05), Vector2(0.75, 0.35), Vector2(0.3, 0.45), Vector2(0.05, 0.15), Vector2(0.1, -0.15)])
			L.call([Vector2(-0.85, 0.6), Vector2(-0.45, 0.25)])
			L.call([Vector2(-0.8, 0.05), Vector2(-0.3, -0.05)])
			L.call([Vector2(-0.6, 0.85), Vector2(-0.2, 0.55)])
		"knife":
			# a throwing knife, point up and right, a ring at the pommel
			L.call([Vector2(-0.35, 0.35), Vector2(0.8, -0.8), Vector2(0.45, -0.25), Vector2(-0.2, 0.2)])
			L.call([Vector2(-0.45, 0.05), Vector2(-0.05, 0.45)])
			A.call(-0.6, 0.6, 0.18, 0.0, TAU)
		"helix":
			# a twist of two strands, the rungs between
			var pa := PackedVector2Array()
			var pb := PackedVector2Array()
			for i in 13:
				var y := -0.85 + 1.7 * float(i) / 12.0
				pa.append(c + Vector2(sin(y * 3.6) * 0.5, y) * r)
				pb.append(c + Vector2(-sin(y * 3.6) * 0.5, y) * r)
				if i % 2 == 1:
					L.call([Vector2(sin(y * 3.6) * 0.5, y), Vector2(-sin(y * 3.6) * 0.5, y)])
			ci.draw_polyline(pa, col, w, true)
			ci.draw_polyline(pb, col, w, true)
		"bowl":
			# a bowl seen from the side, steam rising off it
			L.call([Vector2(-0.8, 0.0), Vector2(0.8, 0.0)])
			A.call(0.0, 0.0, 0.8, 0.0, PI)
			L.call([Vector2(-0.3, 0.8), Vector2(0.3, 0.8)])
			L.call([Vector2(-0.3, -0.2), Vector2(-0.15, -0.5), Vector2(-0.3, -0.8)])
			L.call([Vector2(0.15, -0.2), Vector2(0.3, -0.5), Vector2(0.15, -0.8)])
		"waterskin":
			# a skin bag, its neck tied, a strap over it
			L.call([Vector2(-0.12, -0.85), Vector2(0.12, -0.85)])
			L.call([Vector2(-0.1, -0.85), Vector2(-0.1, -0.5), Vector2(-0.6, -0.15), Vector2(-0.6, 0.55), Vector2(-0.3, 0.85), Vector2(0.3, 0.85),
				Vector2(0.6, 0.55), Vector2(0.6, -0.15), Vector2(0.1, -0.5), Vector2(0.1, -0.85)])
			L.call([Vector2(-0.6, -0.1), Vector2(-0.85, -0.6), Vector2(-0.1, -0.6)])
			L.call([Vector2(-0.3, 0.3), Vector2(0.3, 0.3)])
		"campfire":
			# a flame over two crossed logs
			L.call([Vector2(-0.8, 0.8), Vector2(0.8, 0.45)])
			L.call([Vector2(0.8, 0.8), Vector2(-0.8, 0.45)])
			L.call([Vector2(0.0, 0.45), Vector2(-0.45, 0.05), Vector2(-0.2, -0.35), Vector2(-0.1, -0.05), Vector2(0.05, -0.85), Vector2(0.35, -0.2),
				Vector2(0.45, 0.1), Vector2(0.0, 0.45)])
		"flask":
			# a flask, its neck, a level in it
			L.call([Vector2(-0.18, -0.85), Vector2(0.18, -0.85)])
			L.call([Vector2(-0.12, -0.85), Vector2(-0.12, -0.3), Vector2(-0.65, 0.65), Vector2(0.65, 0.65), Vector2(0.12, -0.3), Vector2(0.12, -0.85)])
			L.call([Vector2(-0.42, 0.25), Vector2(0.42, 0.25)])
		"chip":
			# a chip, its legs
			L.call([Vector2(-0.45, -0.45), Vector2(0.45, -0.45), Vector2(0.45, 0.45), Vector2(-0.45, 0.45), Vector2(-0.45, -0.45)])
			L.call([Vector2(-0.18, -0.18), Vector2(0.18, -0.18), Vector2(0.18, 0.18), Vector2(-0.18, 0.18), Vector2(-0.18, -0.18)])
			for t: float in [-0.25, 0.0, 0.25]:
				L.call([Vector2(t, -0.45), Vector2(t, -0.8)])
				L.call([Vector2(t, 0.45), Vector2(t, 0.8)])
				L.call([Vector2(-0.45, t), Vector2(-0.8, t)])
				L.call([Vector2(0.45, t), Vector2(0.8, t)])
		"reticle":
			# a sight: a ring, its ticks, a dot
			A.call(0.0, 0.0, 0.55, 0.0, TAU)
			L.call([Vector2(0.0, -0.9), Vector2(0.0, -0.3)])
			L.call([Vector2(0.0, 0.3), Vector2(0.0, 0.9)])
			L.call([Vector2(-0.9, 0.0), Vector2(-0.3, 0.0)])
			L.call([Vector2(0.3, 0.0), Vector2(0.9, 0.0)])
			ci.draw_circle(c, 0.08 * r, col)
		_:
			ci.draw_arc(c, 0.7 * r, 0.0, TAU, 28, col, w, true)
			ci.draw_circle(c, 0.15 * r, col)
