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
		"cancha":
			return cancha(rec, mats, parent, ground)
		"tollhouse":
			return tollhouse(rec, mats, parent, ground)
		"qollqa":
			return qollqa(rec, mats, parent, ground)
	return null


## a piece drawn into a chunk's builder (the town, guari/gu_town.gd): the kinds with a floor; its frame pushed and popped here
static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin: Vector3) -> void:
	match kind:
		"platform":
			platform(rec, mats, chunk, ground, B, origin)
		"house":
			house(rec, mats, chunk, ground, B, origin)
		"hall":
			hall(rec, mats, chunk, ground, B, origin)
		"cancha":
			cancha(rec, mats, chunk, ground, B, origin)
		"tollhouse":
			tollhouse(rec, mats, chunk, ground, B, origin)
		"terraces":
			terraces(rec, mats, chunk, ground, B, origin)
		"canal":
			canal(rec, mats, chunk, ground, B, origin)
		"qollqa":
			qollqa(rec, mats, chunk, ground, B, origin)
		"springhouse":
			springhouse(rec, mats, chunk, ground, B, origin)
		"shrine":
			shrine(rec, mats, chunk, ground, B, origin)
		"corral":
			corral(rec, mats, chunk, ground, B, origin)
		"chuno":
			chuno(rec, mats, chunk, ground, B, origin)
		"basin":
			basin(rec, mats, chunk, ground, B, origin)


static func ground_span(ground: Callable, x: float, z: float, yaw: float, hx: float, hz: float) -> Vector2:
	return KBuild.ground_span(ground, x, z, yaw, hx, hz)


static func _root(B: RefCounted, parent: Node3D, mats: Dictionary, name: String, rec: Dictionary, y: float, hx: float, hz: float) -> Node3D:
	return B.call("place", parent, mats, name, rec, y, hx, hz)


## a builder for one piece: its own (placed by _root), or `into`, a chunk's, with the piece's frame pushed (the record's point at
## the floor's height y, turned by its yaw, less the chunk's origin)
static func _begin(into: KBuild, rec: Dictionary, y: float, origin: Vector3) -> KBuild:
	if into == null:
		return KBuild.new()
	into.push(Transform3D(Basis(Vector3.UP, float(rec.get("yaw", 0.0))), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin))
	return into


## a piece drawn into a chunk's builder: pop its frame; its panels [material, local position, width, yaw] go on the chunk's node
static func _end(into: KBuild, parent: Node3D, rec: Dictionary, y: float, origin: Vector3, panels: Array) -> void:
	var yaw := float(rec.get("yaw", 0.0))
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin)
	for P: Array in panels:
		_panel(parent, P[0], xf * (P[1] as Vector3), float(P[2]), yaw + float(P[3]))
	into.pop()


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
## the way up a huaca, as local (x, z) waypoints from beyond its ramp's foot to inside its shrine (the walker tests climb it): the
## main ramp, then along each terrace to the next switchback's foot, up it, and off its top sideways onto the tier above
static func climb_path(rec: Dictionary) -> Array:
	var d := float(rec.get("d", 44.0))
	var tiers := int(rec.get("tiers", 4))
	var th := float(rec.get("tier_h", 4.6))
	var sb := float(rec.get("setback", 6.0))
	var bat := 0.12
	var ramp_run := th * 3.1
	var run := th * 3.0
	var rw := 4.0
	var front := d * 0.5 - bat * th
	var out: Array = [Vector2(0.0, d * 0.5 + ramp_run + 1.5), Vector2(0.0, front - 0.8)]
	for k in range(1, tiers):
		var zi := (d - 2.0 * k * sb) * 0.5 - bat * th - 0.05
		var dir := 1.0 if k % 2 == 1 else -1.0
		var lip := (d - 2.0 * (k - 1) * sb) * 0.5 - bat * th
		var zs := (zi + rw + lip) * 0.5
		var xf := -dir * (run * 0.5 + 1.6)
		out.append_array([Vector2(xf, zs), Vector2(xf, zi + rw * 0.5), Vector2(dir * (run * 0.5 - 0.15), zi + rw * 0.5), Vector2(dir * (run * 0.5 - 0.15), zi - 0.9)])
	var sd := 4.6
	var sz := -(d - 2.0 * (tiers - 1) * sb) * 0.5 + bat * th + sd * 0.5 + 0.15
	out.append_array([Vector2(0.0, sz + sd * 0.5 + 0.9), Vector2(0.0, sz)])
	return out


static func platform(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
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
	var B := _begin(into, rec, y, origin)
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
	# the switchbacks up each tier's face from the terrace below, rising alternately east and west, their parapet only on the
	# outer side (the walker steps off the top sideways onto the tier above: climb_path)
	var run := th * 3.0
	var rw := 4.0
	var climb := climb_path(rec)
	for k in range(1, tiers):
		var dk := d - 2.0 * k * sb
		var zi := dk * 0.5 - bat * th - 0.05
		var dir := 1.0 if k % 2 == 1 else -1.0
		B.ramp_solid("lime_cream", Vector3(-dir * run * 0.5, k * th, zi + rw * 0.5), Vector3(dir * run * 0.5, (k + 1) * th, zi + rw * 0.5), rw, k * th - 0.5, 0.9, "paint_red", true, [dir])
	# THE SHRINE on the top, set back to leave a forecourt where the last ramp comes up: white walls over a red dado, a door to
	# the front, a thatch gable with the finials, its khipu panel
	var ty := tiers * th
	var sw_ := 8.0
	var sd := 4.6
	var sz := -(d - 2.0 * (tiers - 1) * sb) * 0.5 + bat * th + sd * 0.5 + 0.15
	var t := 0.5
	var sh := 3.0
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
	# the khipu panel by the shrine's door: the Apu's name in knotted cords, painted on the lime (kscript_plaques)
	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "qori apu")))
	var ppos := Vector3(2.3, ty + 1.75, sz + sd * 0.5 + 0.02)
	if into != null:
		_end(into, parent, rec, y, origin, [[pmat, ppos, 1.6, 0.0]])
		return null
	var root := _root(B, parent, mats, "GuariPlatform", rec, y, w * 0.5 + 1.0, d * 0.5 + ramp_run * 0.5 + 1.0)
	var kc := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, ramp_run * 0.5)
	root.set_meta("keep_out", [x + kc.x, z + kc.z, w * 0.5 + 1.0, d * 0.5 + ramp_run * 0.5 + 1.0, yaw])
	_panel(root, pmat, ppos, 1.6, 0.0)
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
static func house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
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
	var B := _begin(into, rec, y, origin)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.5, d + 0.5, w + 0.2, d + 0.2, true, true, false, "flags")
	var dx := float(rec.get("door_x", -1.1))
	_house_body(B, w, d, h, dx, false)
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
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariHouse", rec, y, w * 0.5 + 3.6, d * 0.5 + cd * 0.5 + 0.5)


## a house's walls, door and roof in the current frame, its floor at 0 and its door in the front (+z) wall at local x `dx`:
## drystone, or (painted) a red dado to 1 m under white lime; the ichu gable along x with the finials on its ridge
static func _house_body(B: KBuild, w: float, d: float, h: float, dx: float, painted: bool) -> void:
	var t := 0.55
	var door := [[w * 0.5 + dx - 0.5, w * 0.5 + dx + 0.5, 0.0, 1.95]]
	var bands: Array = [["paint_red", 0.0, 1.0], ["lime_white", 1.0, h]] if painted else [["drystone", 0.0, h]]
	for band: Array in bands:
		var key: String = band[0]
		var b0: float = band[1]
		var b1: float = band[2]
		var op := [[float(door[0][0]), float(door[0][1]), -b0, 1.95 - b0]]
		B.wall_openings(key, Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), b0, b1, t, op)
		B.wall(key, Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), b0, b1, t)
		for e: float in [-1.0, 1.0]:
			B.wall(key, Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), b0, b1, t)
	B.box("wood_beam", Vector3(dx, 2.07, d * 0.5 - t * 0.5), Vector3(1.5, 0.22, t + 0.08), 0.0, false)
	var ry: float = B.gable_roof("thatch", "lime_white" if painted else "drystone", 0.0, 0.0, h, w, d, d * 0.52, 0.45, 0.35)
	_finials(B, -w * 0.5 - 0.25, w * 0.5 + 0.25, ry, 0.0)


# ------------------------------------------------------------------------------------------------------------ the canchas
## a cancha: a walled compound on one floor, its houses round a courtyard with their doors on it, the gate in the front wall
## (+z, onto the street); v "small" (two houses and a corral), "mid" (three and a corral), "lord" (three painted houses and a
## storehouse behind lime-painted walls over a red dado, the courtyard flagged)
const CANCHA := {"small": [14.0, 12.0], "mid": [20.0, 16.0], "lord": [28.0, 22.0]}
const CANCHA_PEOPLE := {"small": 9, "mid": 14, "lord": 22}


static func cancha(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var v := str(rec.get("v", "mid"))
	var dims: Array = CANCHA.get(v, CANCHA["mid"])
	var W := float(rec.get("w", dims[0]))
	var D := float(rec.get("d", dims[1]))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, W * 0.5, D * 0.5)
	var y := span.y + 0.15
	var foot := y - span.x + 0.4
	var lord := v == "lord"
	var B := _begin(into, rec, y, origin)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, W + 0.4, D + 0.4, W, D, true, true, false, "flags" if lord else "field")
	# the compound's wall, the gate in the front; a lord's lime-painted over a red dado
	var t := 0.5
	var wh := 2.2 if lord else 1.8
	var bands: Array = [["paint_red", 0.0, 0.9], ["lime_white", 0.9, wh]] if lord else [["drystone", 0.0, wh]]
	for band: Array in bands:
		var key: String = band[0]
		var b0: float = band[1]
		var b1: float = band[2]
		B.wall_openings(key, Vector2(-W * 0.5, D * 0.5 - t * 0.5), Vector2(W * 0.5, D * 0.5 - t * 0.5), b0, b1, t, [[W * 0.5 - 0.95, W * 0.5 + 0.95, -b0, 9.0]])
		B.wall(key, Vector2(-W * 0.5, -D * 0.5 + t * 0.5), Vector2(W * 0.5, -D * 0.5 + t * 0.5), b0, b1, t)
		for e: float in [-1.0, 1.0]:
			B.wall(key, Vector2(e * (W * 0.5 - t * 0.5), -D * 0.5 + t), Vector2(e * (W * 0.5 - t * 0.5), D * 0.5 - t), b0, b1, t)
	var zi := -D * 0.5 + t + 0.05                      # the back wall's inner face
	var xi := W * 0.5 - t - 0.05                       # the side walls' inner faces
	# the houses: one along the back, one or two along the sides, every door on the courtyard
	var hb: Array = {"small": [7.2, 5.2, 2.4], "mid": [8.4, 5.4, 2.5], "lord": [12.0, 6.4, 2.9]}[v]
	var hs: Array = {"small": [5.6, 4.6, 2.3], "mid": [6.4, 4.8, 2.4], "lord": [8.0, 5.6, 2.8]}[v]
	var bx := -1.6 if v == "small" else 0.0
	B.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0.0, zi + float(hb[1]) * 0.5)))
	_house_body(B, hb[0], hb[1], hb[2], 0.0, lord)
	B.pop()
	var z_side := (zi + float(hb[1]) + 0.4 + D * 0.5 - t - 1.6) * 0.5
	var sides: Array = [1.0] if v == "small" else [-1.0, 1.0]
	for e: float in sides:
		B.push(Transform3D(Basis(Vector3.UP, -e * PI * 0.5), Vector3(e * (xi - float(hs[1]) * 0.5), 0.0, z_side)))
		_house_body(B, hs[0], hs[1], hs[2], 0.0, lord)
		B.pop()
	if lord:
		# the storehouse in the back-left corner
		B.push(Transform3D(Basis.IDENTITY, Vector3(-xi + 1.9, 0.0, zi + 1.7)))
		_house_body(B, 3.6, 3.2, 2.2, 0.0, false)
		B.pop()
	else:
		# the llamas' corral: a low drystone pen in the back corner the houses leave
		var cx := -xi + 2.4 if v == "mid" else xi - 2.2
		var c0 := zi
		var c1 := zi + 4.4
		var ex := cx + (2.2 if v == "mid" else -2.0)
		B.wall("drystone", Vector2(ex, c0), Vector2(ex, c1), 0.0, 1.1, 0.4)
		B.wall_openings("drystone", Vector2(cx - 2.2 * signf(ex - cx), c1 - 0.2), Vector2(ex, c1 - 0.2), 0.0, 1.1, 0.4, [[1.0, 2.2, 0.0, 9.0]])
	B.door_ramp("drystone" if not lord else "lime_cream", ground, rec, y, Vector2(0.0, D * 0.5 + 0.2), Vector2(0.0, 1.0), 1.9)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	var root := _root(B, parent, mats, "GuariCancha", rec, y, W * 0.5 + 0.3, D * 0.5 + 0.3)
	root.set_meta("people", CANCHA_PEOPLE.get(v, 12))
	return root


# ------------------------------------------------------------------------------------------------------------ the tollhouse
## the Izani tollhouse on the south road: Talia-style, lime-washed white all over, a flat roof behind a parapet, a door and two
## windows on the road, a stone bench by the door
static func tollhouse(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 12.0
	var d := 7.0
	var h := 3.4
	var t := 0.6
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, w * 0.5 + 1.0, d * 0.5 + 1.5)
	var y := span.y + 0.2
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w + 0.3, d + 0.3, true, true, false, "flags")
	B.wall_openings("lime_white", Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), 0.0, h, t,
		[[w * 0.5 - 0.6, w * 0.5 + 0.6, 0.0, 2.3], [2.0, 3.2, 1.2, 2.2], [w - 3.2, w - 2.0, 1.2, 2.2]])
	B.wall("lime_white", Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall("lime_white", Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), 0.0, h, t)
	B.box("wood_beam", Vector3(0.0, 2.42, d * 0.5 - t * 0.5), Vector3(1.8, 0.24, t + 0.08), 0.0, false)
	# the flat roof on its beams, the parapet round it
	B.box("lime_cream", Vector3(0.0, h + 0.15, 0.0), Vector3(w, 0.3, d), 0.0, true)
	for e: float in [-1.0, 1.0]:
		B.box("lime_white", Vector3(0.0, h + 0.5, e * (d * 0.5 - 0.15)), Vector3(w, 0.4, 0.3), 0.0, false)
		B.box("lime_white", Vector3(e * (w * 0.5 - 0.15), h + 0.5, 0.0), Vector3(0.3, 0.4, d - 0.6), 0.0, false)
	B.box("ashlar", Vector3(-2.4, 0.22, d * 0.5 + 0.45), Vector3(2.2, 0.44, 0.5), 0.0, true)
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.3), Vector2(0.0, 1.0), 1.8)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariTollhouse", rec, y, w * 0.5 + 0.5, d * 0.5 + 1.0)


# ------------------------------------------------------------------------------------------------------------ the hall
static func hall(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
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
	var B := _begin(into, rec, y, origin)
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
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariHall", rec, y, w * 0.5 + 0.8, (d + porch) * 0.5 + 0.8)


# ------------------------------------------------------------------------------------------------------------ the terraces
## a flight of terraces climbing toward local -z from the record's point: each tread a fill to its level, soil on top, the
## drystone riser proud of it by a lip
static func terraces(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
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
	var B := _begin(into, rec, y, origin)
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
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	var root := _root(B, parent, mats, "GuariTerraces", rec, y, w * 0.5 + 0.5, L * 0.5 + 0.5)
	var kc := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, -L * 0.5)
	root.set_meta("keep_out", [x + kc.x, z + kc.z, w * 0.5 + 0.5, L * 0.5 + 0.5, yaw])
	return root


# ------------------------------------------------------------------------------------------------------------ the canal
## a stone-lined canal along local x (length L), its water at the record's level (default: just under the lowest ground)
## a stone-lined canal along local x (length L): its channel built up on the ground, its lining walls down to the lowest ground
## under it; its water at the record's `level` (a chain's segment: guari/gu_town.gd) or 0.41 m over the highest ground under it;
## the water core/water's still surface, drawn into the builder (one surface a chunk)
static func canal(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var L := float(rec.get("len", 40.0))
	var cw := float(rec.get("w", 1.1))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, L * 0.5, cw * 0.5 + 0.6)
	var y := (float(rec["level"]) + 0.14) if rec.has("level") else span.y + 0.55
	var foot := maxf(y - span.x + 0.3, 0.7)
	var B := _begin(into, rec, y, origin)
	B.box("ashlar", Vector3(0.0, (-foot - 0.4) * 0.5, 0.0), Vector3(L, foot - 0.4, cw + 1.2), 0.0, true, ["top"])
	B.box("ashlar", Vector3(0.0, -0.5, 0.0), Vector3(L, 0.2, cw), 0.0, true)
	for e: float in [-1.0, 1.0]:
		B.box("ashlar", Vector3(0.0, (-0.4 + 0.1) * 0.5, e * (cw * 0.5 + 0.3)), Vector3(L, 0.5, 0.6), 0.0, true)
	var hl := L * 0.5 - 0.02
	var hw := cw * 0.5
	B.quad_uv("water", Vector3(-hl, -0.14, -hw), Vector3(hl, -0.14, -hw), Vector3(hl, -0.14, hw), Vector3(-hl, -0.14, hw), Vector3.UP, 0.0, L / 4.0)
	if bool(rec.get("bridge", false)):
		# a slab bridge where a street meets the road the canal runs down: the slab over the coping, a stone ramp down each side
		B.box("ashlar", Vector3(0.0, 0.04, 0.0), Vector3(2.4, 0.16, cw + 1.6), 0.0, true)
		# the ramps rise to the slab's top (0.12 m over the canal's frame): drawn in a frame raised to it, so no lip is left
		B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.12, 0.0)))
		for e: float in [-1.0, 1.0]:
			B.door_ramp("ashlar", ground, rec, y + 0.12, Vector2(0.0, e * (cw * 0.5 + 0.8)), Vector2(0.0, e), 2.4)
		B.pop()
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariCanal", rec, y, L * 0.5 + 0.6, cw * 0.5 + 0.7)


# ------------------------------------------------------------------------------------------------------------ the spring
## the spring-house at the bake's spring (godot/data/guari/ground.json springs; the record's point is the outlet at the block's foot,
## its front facing down the slope, +z): a stone chamber built over the outlet on a footing (the ground falls away before it, so
## its floor stands above all of it: nothing of the ground fills it), its pool inside, a lintelled opening, a stone trough before
## it; the town's canal begins past the trough (settlements/guari/src/40-gu-town.js)
static func springhouse(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var mid := Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, 1.5)
	var span := ground_span(ground, x + mid.x, z + mid.z, yaw, 2.6, 2.6)
	var y := span.y + 0.05
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	var w := 3.6
	var t := 0.6
	var z0 := -1.0
	var z1 := 2.4
	var h := 2.4
	B.frustum("drystone", 0.0, (z0 + z1) * 0.5 + 0.8, -foot, 0.0, w + 0.6, z1 - z0 + 2.2, w + 0.4, z1 - z0 + 2.0, true, true, false, "flags")
	B.wall("drystone", Vector2(-w * 0.5, z0 + t * 0.5), Vector2(w * 0.5, z0 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * (w * 0.5 - t * 0.5), z0 + t), Vector2(e * (w * 0.5 - t * 0.5), z1), 0.0, h, t)
	B.box("ashlar", Vector3(0.0, h - 0.35, z1 - 0.3), Vector3(w - 2.0 * t, 0.7, 0.6), 0.0, true)     # the lintel over the opening
	B.box("ashlar", Vector3(0.0, h + 0.12, (z0 + z1) * 0.5), Vector3(w + 0.6, 0.24, z1 - z0 + 0.6), 0.0, true)
	# the pool inside at the spring's level, the sill across the opening, the trough before it
	B.box("ashlar", Vector3(0.0, 0.2, z1 - 0.15), Vector3(w - 2.0 * t, 0.4, 0.3), 0.0, true)
	B.quad_uv("water", Vector3(-w * 0.5 + t, 0.3, z0 + t), Vector3(w * 0.5 - t, 0.3, z0 + t), Vector3(w * 0.5 - t, 0.3, z1 - 0.3), Vector3(-w * 0.5 + t, 0.3, z1 - 0.3), Vector3.UP, 0.0, 1.0)
	for e: float in [-1.0, 1.0]:
		B.box("ashlar", Vector3(e * 1.25, 0.35, z1 + 0.85), Vector3(0.3, 0.7, 1.7), 0.0, true)
	B.box("ashlar", Vector3(0.0, 0.35, z1 + 1.55), Vector3(2.2, 0.7, 0.3), 0.0, true)
	B.quad_uv("water", Vector3(-1.1, 0.26, z1 + 0.05), Vector3(1.1, 0.26, z1 + 0.05), Vector3(1.1, 0.26, z1 + 1.4), Vector3(-1.1, 0.26, z1 + 1.4), Vector3.UP, 0.0, 1.0)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariSpringhouse", rec, y, 3.0, 4.0)


## the plaza's basin: a stone-rimmed pool fed by the spring's canal from the north, its water at the record's level
static func basin(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var hx := float(rec.get("hx", 5.5))
	var hz := float(rec.get("hz", 3.6))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, hx, hz)
	var y := span.x
	var lv := float(rec.get("level", span.y + 0.4)) - y
	var foot := 0.4
	var B := _begin(into, rec, y, origin)
	var t := 0.6
	var rim := lv + 0.3
	B.box("ashlar", Vector3(0.0, (lv - 0.7 - foot) * 0.5, 0.0), Vector3(2.0 * hx, lv - 0.7 + foot, 2.0 * hz), 0.0, true)
	B.wall("ashlar", Vector2(-hx, -hz + t * 0.5), Vector2(hx, -hz + t * 0.5), -foot, rim, t)
	B.wall("ashlar", Vector2(-hx, hz - t * 0.5), Vector2(hx, hz - t * 0.5), -foot, rim, t)
	for e: float in [-1.0, 1.0]:
		B.wall("ashlar", Vector2(e * (hx - t * 0.5), -hz + t), Vector2(e * (hx - t * 0.5), hz - t), -foot, rim, t)
	B.quad_uv("water", Vector3(-hx + t, lv, -hz + t), Vector3(hx - t, lv, -hz + t), Vector3(hx - t, lv, hz - t), Vector3(-hx + t, lv, hz - t), Vector3.UP, 0.0, 2.0)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariBasin", rec, y, hx + 0.5, hz + 0.5)


# ------------------------------------------------------------------------------------------------------------ the hamlets' pieces
## a wayside shrine (the Guari's hamlets, core/hamlet/ext/21-hamlet-guari.js gu_shrine): a small painted house on a plinth, its door
## on the front (+z), a ramp up to it
static func shrine(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 5.2
	var d := 4.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, w * 0.5 + 0.6, d * 0.5 + 0.6)
	var y := span.y + 0.5
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 1.2, d + 1.2, w + 0.8, d + 0.8, true, true, false, "lime_cream")
	_house_body(B, w, d, 2.3, 0.0, true)
	B.door_ramp("lime_cream", ground, rec, y, Vector2(0.0, d * 0.5 + 0.4), Vector2(0.0, 1.0), 1.4)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariShrine", rec, y, w * 0.5 + 0.8, d * 0.5 + 1.5)


## a llama corral (gu_corral): drystone walls 1.2 m over the highest ground inside, their footing past the lowest, a gate on the
## front (+z)
static func corral(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var W := float(rec.get("w", 14.0))
	var D := float(rec.get("d", 10.0))
	var t := 0.5
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, W * 0.5, D * 0.5)
	var y := span.y
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.wall_openings("drystone", Vector2(-W * 0.5, D * 0.5 - t * 0.5), Vector2(W * 0.5, D * 0.5 - t * 0.5), -foot, 1.2, t, [[W * 0.5 - 1.2, W * 0.5 + 1.2, -20.0, 20.0]])
	B.wall("drystone", Vector2(-W * 0.5, -D * 0.5 + t * 0.5), Vector2(W * 0.5, -D * 0.5 + t * 0.5), -foot, 1.2, t)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * (W * 0.5 - t * 0.5), -D * 0.5 + t), Vector2(e * (W * 0.5 - t * 0.5), D * 0.5 - t), -foot, 1.2, t)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariCorral", rec, y, W * 0.5 + 0.3, D * 0.5 + 0.3)


## a chuño floor (gu_chuno): the flagged ground the potatoes are trodden and frozen on, a low drystone kerb round it, the heaps on it
static func chuno(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var W := float(rec.get("w", 12.0))
	var D := float(rec.get("d", 8.0))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, W * 0.5, D * 0.5)
	var y := span.y + 0.12
	var foot := y - span.x + 0.3
	var B := _begin(into, rec, y, origin)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, W, D, W - 0.2, D - 0.2, true, true, false, "flags")
	for k in range(3):
		B.cone("field", -W * 0.25 + k * W * 0.25, (k - 1) * 0.9, -0.05, 0.45, 0.9, 0.15, 9, true, false, false)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariChuno", rec, y, W * 0.5 + 0.2, D * 0.5 + 0.2)


# ------------------------------------------------------------------------------------------------------------ the qollqa
## a qollqa: a round drystone storehouse on its footing, its door (a lintelled gap) on the front (+z), a conical ichu roof
static func qollqa(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := ground_span(ground, x, z, yaw, 2.8, 2.8)
	var y := span.y + 0.15
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.cone("drystone", 0.0, 0.0, -foot, 0.0, 2.75, 2.6, 20, true, false, true)
	B.shell("drystone", 0.0, 0.0, 0.0, 2.4, 2.4, 2.3, 1.9, 1.85, 20, PI * 0.5, 0.2, true, true)
	B.box("wood_beam", Vector3(0.0, 2.0, 2.12), Vector3(1.5, 0.22, 0.6), 0.0, false)
	B.box("drystone", Vector3(0.0, 2.25, 2.12), Vector3(1.5, 0.28, 0.6), 0.0, true)
	B.cone("thatch", 0.0, 0.0, 2.4, 4.5, 2.85, 0.12, 20, true, true, true)
	B.door_ramp("drystone", ground, rec, y, Vector2(0.0, 2.75), Vector2(0.0, 1.0), 1.4)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _root(B, parent, mats, "GuariQollqa", rec, y, 3.0, 3.0)
