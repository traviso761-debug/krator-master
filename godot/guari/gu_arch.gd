extends RefCounted
## The Guari's architecture (kits/guari/PLAN.md section 5; biomes/ehighlands/PLAN-PLATEAU.md G2), drawn natively in Godot through
## krator/kbuild.gd on the kit's materials (guari/gu_materials.gd). Each builder takes a record {x, z, yaw, ...} and the ground's
## height (a Callable (x, z) -> y, world metres) and returns the building's root: its floor level sits on the highest ground
## under its footprint, its footing reaches down past the lowest, so nothing floats and nothing is buried (godot/CLAUDE.md rule 2).
## The root carries meta "keep_out" [cx, cz, hx, hz, yaw]: the ground the flora and the sward leave clear.
##   platform  the huaca: stepped tiers of rubble faced in battered lime plaster, painted (white and red bodies), a relief frieze
##             band under each tier's lip (the step-fret wave, the fanged owl-warrior), the long processional ramp up the front
##             and switchback ramps up the terraces (ramps, not stairs), a gabled shrine on the top with its khipu panel
##   house     drystone, a steep gable of ichu thatch with the carved ridge finials (the Moche house models' roof-combs: a row of
##             clubs, an owl's head at each gable), a walled corral behind, the chuño-drying platform by the door
##   hall      a bench's hall: lime-plastered white over a red dado, a deep porch on wooden posts under one thatch roof, the finials
##   terraces  the re-cleared terraces: drystone risers, the field soil on each tread
##   canal     a stone-lined canal, its water core/water's still surface
## Interiors and furniture are the props session's (kits/guari/PLAN.md section 6): the builders leave the rooms empty and open.

const KBuild := preload("res://krator/kbuild.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")
const GuMaterials := preload("res://guari/gu_materials.gd")


static func build(kind: String, rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	match kind:
		"platform":
			return platform(rec, mats, parent, ground)
		"house":
			return house(rec, mats, parent, ground)
		"hall":
			return hall(rec, mats, parent, ground)
		"terraces":
			return terraces(rec, mats, parent, ground)
		"canal":
			return canal(rec, mats, parent, ground)
	return null


static func ground_span(ground: Callable, x: float, z: float, yaw: float, hx: float, hz: float) -> Vector2:
	return KBuild.ground_span(ground, x, z, yaw, hx, hz)


static func _root(B: RefCounted, parent: Node3D, mats: Dictionary, name: String, rec: Dictionary, y: float, hx: float, hz: float) -> Node3D:
	return B.call("place", parent, mats, name, rec, y, hx, hz)


## the carved clubs along a ridge (the roof-comb) and an owl's head at each gable: ridge along local x at height ry
static func _finials(B: RefCounted, x0: float, x1: float, ry: float, z: float, step := 1.1) -> void:
	var n := maxi(2, int((x1 - x0) / step))
	for i in range(n + 1):
		var x := lerpf(x0 + 0.3, x1 - 0.3, float(i) / float(n))
		B.call("cone", "wood_carved", x, z, ry - 0.15, ry + 0.42, 0.075, 0.06, 6, false, false, false)
		B.call("cone", "wood_carved", x, z, ry + 0.42, ry + 0.62, 0.12, 0.0, 6, false, false, false)
	for end: float in [-1.0, 1.0]:
		var x := x0 if end < 0.0 else x1
		B.call("box", "wood_carved", Vector3(x, ry + 0.22, z), Vector3(0.36, 0.44, 0.36), 0.0, false)
		B.call("box", "wood_carved", Vector3(x, ry + 0.50, z), Vector3(0.10, 0.16, 0.42), 0.0, false)   # the ear tufts
		for e: float in [-1.0, 1.0]:
			B.call("box", "lime_white", Vector3(x + end * 0.185, ry + 0.27, z + e * 0.09), Vector3(0.02, 0.12, 0.12), 0.0, false)
			B.call("box", "lime_black", Vector3(x + end * 0.195, ry + 0.27, z + e * 0.09), Vector3(0.02, 0.05, 0.05), 0.0, false)


# ------------------------------------------------------------------------------------------------------------ the huaca
static func platform(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var w := float(rec.get("w", 56.0))
	var d := float(rec.get("d", 44.0))
	var tiers := int(rec.get("tiers", 4))
	var th := float(rec.get("tier_h", 4.6))
	var sb := float(rec.get("setback", 6.0))
	var bat := 0.12                                   # the batter: 12 cm in a metre
	var ramp_run := th * 3.1                          # the main ramp's run (a grade of about 18 degrees)
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, w * 0.5 + 2.0, d * 0.5 + ramp_run + 2.0)
	var y := span.y + 0.2
	var foot := y - span.x + 0.6
	var B := KBuild.new()
	# the footing (the rubble core's ashlar skirt) down to the lowest ground under the platform and its ramp
	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 1.2, d + 1.2, w + 0.4, d + 0.4, true, true, false, "lime_cream")
	var body := ["lime_white", "paint_red", "lime_white", "paint_red", "lime_white"]
	var friezes := ["frieze_wave", "frieze_owl", "frieze_wave", "frieze_owl", "frieze_wave"]
	for k in range(tiers):
		var y0 := k * th
		var y1 := (k + 1) * th
		var wk := w - 2.0 * k * sb
		var dk := d - 2.0 * k * sb
		var wt := wk - 2.0 * bat * th
		var dt := dk - 2.0 * bat * th
		B.frustum(body[k % body.size()], 0.0, 0.0, y0, y1, wk, dk, wt, dt, true, true, false, "lime_cream")
		# the frieze band under the lip: 1.6 m tall, 0.35 m below the top, 3 cm proud of the battered face, on all four faces
		var fy0 := y1 - 0.35 - 1.6
		var fy1 := y1 - 0.35
		var hw_at := func(yy: float, half0: float) -> float: return half0 - bat * (yy - y0) + 0.03
		var fk: String = friezes[k % friezes.size()]
		var flen := GuMaterials.frieze_len("wave" if fk == "frieze_wave" else "owl")
		for side in range(4):
			var along_x := side < 2
			var sgn := 1.0 if side % 2 == 0 else -1.0
			var half_run := (wk if along_x else dk) * 0.5 - 0.9
			var off0: float = hw_at.call(fy0, (dk if along_x else wk) * 0.5)
			var off1: float = hw_at.call(fy1, (dk if along_x else wk) * 0.5)
			var n := (Vector3(0.0, bat, sgn) if along_x else Vector3(sgn, bat, 0.0)).normalized()
			var reps := maxf(1.0, roundf(2.0 * half_run / flen))
			var a: Vector3
			var b: Vector3
			var c: Vector3
			var dd: Vector3
			if along_x:
				a = Vector3(-half_run * sgn, fy0, off0 * sgn)
				b = Vector3(half_run * sgn, fy0, off0 * sgn)
				c = Vector3(half_run * sgn, fy1, off1 * sgn)
				dd = Vector3(-half_run * sgn, fy1, off1 * sgn)
			else:
				a = Vector3(off0 * sgn, fy0, half_run * sgn)
				b = Vector3(off0 * sgn, fy0, -half_run * sgn)
				c = Vector3(off1 * sgn, fy1, -half_run * sgn)
				dd = Vector3(off1 * sgn, fy1, half_run * sgn)
			B.quad_uv(fk, a, b, c, dd, n, 0.0, reps)
	# THE RAMPS: the processional ramp straight up the front (+z) to the first terrace, walled on both sides; then a switchback
	# up each tier's front face from the terrace below, rising alternately east and west
	var front := d * 0.5 - bat * th
	var rf := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, d * 0.5 + ramp_run)
	var g_foot := minf(0.0, float(ground.call(x + rf.x, z + rf.z)) - y)
	B.ramp_solid("lime_cream", Vector3(0.0, g_foot, d * 0.5 + ramp_run), Vector3(0.0, th, front), 6.0, -foot, 1.0, "paint_red")
	# the way up, as local (x, z) waypoints (the walker test climbs it): the main ramp, then along each terrace to the next
	# switchback's foot, up it, and off its top sideways onto the tier above (its parapet only on the outer side)
	var run := th * 3.0
	var rw := 4.0
	var climb: Array = [Vector2(0.0, d * 0.5 + ramp_run + 1.5), Vector2(0.0, front - 0.8)]
	for k in range(1, tiers):
		var dk := d - 2.0 * k * sb
		var zi := dk * 0.5 - bat * th - 0.05
		var dir := 1.0 if k % 2 == 1 else -1.0
		B.ramp_solid("lime_cream", Vector3(-dir * run * 0.5, k * th, zi + rw * 0.5), Vector3(dir * run * 0.5, (k + 1) * th, zi + rw * 0.5), rw, k * th - 0.5, 0.9, "paint_red", true, [dir])
		var lip := (d - 2.0 * (k - 1) * sb) * 0.5 - bat * th
		var zs := (zi + rw + lip) * 0.5
		var xf := -dir * (run * 0.5 + 1.6)
		climb.append_array([Vector2(xf, zs), Vector2(xf, zi + rw * 0.5), Vector2(dir * (run * 0.5 - 0.15), zi + rw * 0.5), Vector2(dir * (run * 0.5 - 0.15), zi - 0.9)])
	# THE SHRINE on the top, set back to leave a forecourt where the last ramp comes up: white walls over a red dado, a door to
	# the front, a thatch gable with the finials, its khipu panel
	var ty := tiers * th
	var sw_ := 8.0
	var sd := 4.6
	var sz := -(d - 2.0 * (tiers - 1) * sb) * 0.5 + bat * th + sd * 0.5 + 0.15
	var t := 0.5
	var sh := 3.0
	climb.append_array([Vector2(0.0, sz + sd * 0.5 + 0.9), Vector2(0.0, sz)])
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, sz)))
	for band: Array in [["paint_red", 0.0, 1.0], ["lime_white", 1.0, sh]]:
		var key: String = band[0]
		var b0: float = band[1]
		var b1: float = band[2]
		var door := [[sw_ * 0.5 - 0.7, sw_ * 0.5 + 0.7, -b0, 2.3 - b0]]
		B.wall_openings(key, Vector2(-sw_ * 0.5, sd * 0.5 - t * 0.5), Vector2(sw_ * 0.5, sd * 0.5 - t * 0.5), ty + b0, ty + b1, t, door)
		B.wall(key, Vector2(-sw_ * 0.5, -sd * 0.5 + t * 0.5), Vector2(sw_ * 0.5, -sd * 0.5 + t * 0.5), ty + b0, ty + b1, t)
		for e: float in [-1.0, 1.0]:
			B.wall(key, Vector2(e * (sw_ * 0.5 - t * 0.5), -sd * 0.5 + t), Vector2(e * (sw_ * 0.5 - t * 0.5), sd * 0.5 - t), ty + b0, ty + b1, t)
	B.box("wood_beam", Vector3(0.0, ty + 2.42, sd * 0.5 - t * 0.5), Vector3(1.9, 0.24, t + 0.1), 0.0, false)
	var ry: float = B.gable_roof("thatch", "lime_white", 0.0, 0.0, ty + sh, sw_, sd, sd * 0.55, 0.5, 0.35)
	_finials(B, -sw_ * 0.5 - 0.3, sw_ * 0.5 + 0.3, ry, 0.0)
	B.pop()
	var root := _root(B, parent, mats, "GuariPlatform", rec, y, w * 0.5 + 1.0, d * 0.5 + ramp_run * 0.5 + 1.0)
	var kc := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, ramp_run * 0.5)
	root.set_meta("keep_out", [x + kc.x, z + kc.z, w * 0.5 + 1.0, d * 0.5 + ramp_run * 0.5 + 1.0, yaw])
	# the khipu panel by the shrine's door: the Apu's name in knotted cords, painted on the lime (kscript_plaques)
	_panel(root, Plaques.qori_plaque_mat(str(rec.get("panel", "qori apu"))), Vector3(2.3, ty + 1.75, sz + sd * 0.5 + 0.02), 1.6, 0.0)
	root.set_meta("top_y", y + ty)
	root.set_meta("ramp_foot", Vector3(0.0, 0.0, d * 0.5 + ramp_run))
	root.set_meta("climb", climb)
	return root


## a plaque on a wall: a quad facing local +z (turned by yaw), width w, its texture's aspect kept
static func _panel(parent: Node3D, mat: StandardMaterial3D, pos: Vector3, w: float, yaw: float) -> void:
	var tex: Texture2D = mat.albedo_texture
	var h := w * float(tex.get_height()) / maxf(1.0, float(tex.get_width()))
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.name = "Plaque"
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


# ------------------------------------------------------------------------------------------------------------ the house
static func house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var w := float(rec.get("w", 7.2))
	var d := float(rec.get("d", 5.2))
	var h := float(rec.get("h", 2.4))
	var t := 0.55
	var cd := 7.0                                     # the corral behind (-z), its depth
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z - 0.0, yaw, w * 0.5 + 2.5, d * 0.5 + cd)
	var y := span.y + 0.15
	var foot := y - span.x + 0.4
	var B := KBuild.new()
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.5, d + 0.5, w + 0.2, d + 0.2, true, true, false, "flags")
	var dx := float(rec.get("door_x", -1.1))
	B.wall_openings("drystone", Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), 0.0, h, t, [[w * 0.5 + dx - 0.5, w * 0.5 + dx + 0.5, 0.0, 1.95]])
	B.wall("drystone", Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), 0.0, h, t)
	B.box("wood_beam", Vector3(dx, 2.07, d * 0.5 - t * 0.5), Vector3(1.5, 0.22, t + 0.08), 0.0, false)
	var ry: float = B.gable_roof("thatch", "drystone", 0.0, 0.0, h, w, d, d * 0.52, 0.45, 0.35)
	_finials(B, -w * 0.5 - 0.25, w * 0.5 + 0.25, ry, 0.0)
	# the corral behind: a drystone wall round it, the gate on its west side
	var c0 := -d * 0.5 - 0.1
	var c1 := c0 - cd
	var cw := w + 1.6
	B.wall("drystone", Vector2(-cw * 0.5, c1 + 0.25), Vector2(cw * 0.5, c1 + 0.25), -foot, 1.25, 0.5)
	B.wall("drystone", Vector2(cw * 0.5 - 0.25, c1 + 0.5), Vector2(cw * 0.5 - 0.25, c0), -foot, 1.25, 0.5)
	B.wall_openings("drystone", Vector2(-cw * 0.5 + 0.25, c1 + 0.5), Vector2(-cw * 0.5 + 0.25, c0), -foot, 1.25, 0.5, [[2.6, 4.2, 0.0, 9.0]])
	# the chuño platform by the door: a low stone dais, flagged
	B.frustum("drystone", w * 0.5 + 1.9, d * 0.5 - 0.6, -foot, 0.55, 3.2, 3.0, 3.0, 2.8, true, true, false, "flags")
	B.door_ramp("drystone", ground, rec, y, Vector2(dx, d * 0.5 + 0.1), Vector2(0.0, 1.0), 1.4)
	return _root(B, parent, mats, "GuariHouse", rec, y, w * 0.5 + 3.6, d * 0.5 + cd * 0.5 + 0.5)


# ------------------------------------------------------------------------------------------------------------ the hall
static func hall(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var w := float(rec.get("w", 18.0))
	var d := float(rec.get("d", 10.0))
	var h := 3.4
	var t := 0.6
	var porch := 3.6
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, w * 0.5 + 1.0, d * 0.5 + porch + 1.0)
	var y := span.y + 0.25
	var foot := y - span.x + 0.4
	var B := KBuild.new()
	# the plinth under the hall and its porch, flagged on top; a stone ramp up to the porch where the ground falls away
	B.frustum("ashlar", 0.0, porch * 0.5, -foot, 0.0, w + 0.8, d + porch + 0.8, w + 0.5, d + porch + 0.5, true, true, false, "flags")
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + porch + 0.25), Vector2(0.0, 1.0), 2.4)
	# the walls: a red dado to 1.1 m, white lime above; the front wall rises to meet the roof over the porch
	var roof_cz := porch * 0.5
	var hw := (d + porch) * 0.5
	var rise := hw * 0.5
	var front_top := h + rise - 0.5 * absf(d * 0.5 - roof_cz) - 0.05
	for band: Array in [["paint_red", 0.0, 1.1], ["lime_white", 1.1, -1.0]]:
		var key: String = band[0]
		var b0: float = band[1]
		var b1: float = band[2]
		var door := [[w * 0.5 - 1.1, w * 0.5 + 1.1, -b0, 2.6 - b0]]
		B.wall_openings(key, Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), b0, front_top if b1 < 0.0 else b1, t, door)
		B.wall(key, Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), b0, h if b1 < 0.0 else b1, t)
		for e: float in [-1.0, 1.0]:
			B.wall(key, Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), b0, h if b1 < 0.0 else b1, t)
	B.box("wood_beam", Vector3(0.0, 2.72, d * 0.5 - t * 0.5), Vector3(2.8, 0.26, t + 0.1), 0.0, false)
	# the porch: six posts on stone bases carrying a beam under the eave
	var pz := d * 0.5 + porch - 0.45
	var ey := h + rise - 0.5 * (hw + 0.6)
	for i in range(6):
		var px := lerpf(-w * 0.5 + 0.6, w * 0.5 - 0.6, float(i) / 5.0)
		B.box("ashlar", Vector3(px, 0.15, pz), Vector3(0.6, 0.3, 0.6), 0.0, true)
		B.cone("wood_beam", px, pz, 0.3, ey - 0.3, 0.17, 0.15, 10, false, false, true)
	B.box("wood_beam", Vector3(0.0, ey - 0.18, pz), Vector3(w + 0.6, 0.36, 0.4), 0.0, false)
	var ry: float = B.gable_roof("thatch", "lime_white", 0.0, roof_cz, h, w, d + porch, rise, 0.6, 0.38)
	_finials(B, -w * 0.5 - 0.35, w * 0.5 + 0.35, ry, roof_cz, 1.2)
	return _root(B, parent, mats, "GuariHall", rec, y, w * 0.5 + 0.8, (d + porch) * 0.5 + 0.8)


# ------------------------------------------------------------------------------------------------------------ the terraces
## a flight of terraces climbing toward local -z from the record's point: each tread a fill to its level, soil on top, the
## drystone riser proud of it by a lip
static func terraces(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var w := float(rec.get("w", 34.0))
	var n := int(rec.get("steps", 5))
	var rise := float(rec.get("rise", 1.3))
	var tread := float(rec.get("tread", 5.5))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var L := n * tread
	var B0 := Basis(Vector3.UP, yaw)
	var kc0 := B0 * Vector3(0.0, 0.0, -L * 0.5)
	var span := ground_span(ground, x + kc0.x, z + kc0.z, yaw, w * 0.5, L * 0.5)
	var y := span.x
	# each tread levelled where the ground stands under its middle (cut and fill), at least a low riser above the one below;
	# the record's rise the most a riser climbs
	var tops: Array = []
	var prev := 0.0
	for k in range(n):
		var m := B0 * Vector3(0.0, 0.0, -(k + 0.5) * tread)
		var gk := float(ground.call(x + m.x, z + m.z)) - y
		var top := clampf(gk + 0.25, prev + 0.45, prev + rise)
		tops.append(top)
		prev = top
	var B := KBuild.new()
	for k in range(n):
		var top: float = tops[k]
		var z0 := -k * tread
		var z1 := z0 - tread
		B.box("field", Vector3(0.0, (top - 0.6) * 0.5, (z0 + z1) * 0.5 - 0.25), Vector3(w - 0.4, top + 0.6, tread - 0.5), 0.0, true, ["bottom"])
		B.box("drystone", Vector3(0.0, (top + 0.25 - 0.6) * 0.5, z0 - 0.25), Vector3(w, top + 0.85, 0.5), 0.0, true, ["bottom"])
	# the flanks: a drystone wall up each side
	for e: float in [-1.0, 1.0]:
		for k in range(n):
			var top: float = tops[k]
			B.box("drystone", Vector3(e * w * 0.5, (top + 0.25 - 0.6) * 0.5, -k * tread - tread * 0.5), Vector3(0.5, top + 0.85, tread), 0.0, true, ["bottom"])
	var root := _root(B, parent, mats, "GuariTerraces", rec, y, w * 0.5 + 0.5, L * 0.5 + 0.5)
	var kc := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, -L * 0.5)
	root.set_meta("keep_out", [x + kc.x, z + kc.z, w * 0.5 + 0.5, L * 0.5 + 0.5, yaw])
	return root


# ------------------------------------------------------------------------------------------------------------ the canal
## a stone-lined canal along local x (length L), its water at the record's level (default: just under the lowest ground)
static func canal(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var L := float(rec.get("len", 40.0))
	var cw := float(rec.get("w", 1.1))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	# the channel built up along the contour: its bed over the highest ground under it, its lining walls down to the lowest
	var span := ground_span(ground, x, z, yaw, L * 0.5, cw * 0.5 + 0.6)
	var y := span.y + 0.55
	var foot := y - span.x + 0.3
	var B := KBuild.new()
	B.box("ashlar", Vector3(0.0, (-foot - 0.4) * 0.5, 0.0), Vector3(L, foot - 0.4, cw + 1.2), 0.0, true, ["top"])
	B.box("ashlar", Vector3(0.0, -0.5, 0.0), Vector3(L, 0.2, cw), 0.0, true)
	for e: float in [-1.0, 1.0]:
		B.box("ashlar", Vector3(0.0, (-0.4 + 0.1) * 0.5, e * (cw * 0.5 + 0.3)), Vector3(L, 0.5, 0.6), 0.0, true)
	var root := _root(B, parent, mats, "GuariCanal", rec, y, L * 0.5 + 0.6, cw * 0.5 + 0.7)
	var water := MeshInstance3D.new()
	water.name = "Water"
	var pm := PlaneMesh.new()
	pm.size = Vector2(L - 0.05, cw)
	water.mesh = pm
	water.material_override = mats.get("water")
	water.position = Vector3(0.0, -0.14, 0.0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(water)
	return root
